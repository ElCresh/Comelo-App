// Whether someone is signed in on this device, and the ways in and out.

import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/account_api.dart';
import '../api/api_error.dart';
import '../data/account_models.dart';
import '../data/pantry_store.dart';
import '../providers.dart';
import '../sync/engine/sync_engine.dart';
import '../sync/engine/sync_scheduler.dart';
import 'token_store.dart';

sealed class SessionState {
  const SessionState();
}

/// The stored session has not been read yet.
final class SessionLoading extends SessionState {
  const SessionLoading();
}

/// No one is signed in. [expired] when the server refused the token: the
/// data of the person is still on the device.
final class SignedOutState extends SessionState {
  const SignedOutState({this.expired = false});

  final bool expired;
}

final class SignedInState extends SessionState {
  const SignedInState(this.account);

  final AccountInfo account;
}

sealed class SignInOutcome {
  const SignInOutcome();
}

final class SignInSucceeded extends SignInOutcome {
  const SignInSucceeded();
}

/// The account has two-factor authentication: ask for the code and repeat.
final class TwoFactorRequired extends SignInOutcome {
  const TwoFactorRequired();
}

final class InvalidCredentials extends SignInOutcome {
  const InvalidCredentials();
}

final class InvalidTwoFactorCode extends SignInOutcome {
  const InvalidTwoFactorCode();
}

/// The server could not be reached or failed.
final class SignInOffline extends SignInOutcome {
  const SignInOffline();
}

final class SignInRateLimited extends SignInOutcome {
  const SignInRateLimited();
}

sealed class RegisterOutcome {
  const RegisterOutcome();
}

final class Registered extends RegisterOutcome {
  const Registered();
}

final class RegistrationClosed extends RegisterOutcome {
  const RegistrationClosed();
}

/// The server refused these [fields] (by name; its texts are not kept, as
/// they are not in the language of the app).
final class RegisterInvalid extends RegisterOutcome {
  const RegisterInvalid(this.fields);

  final Set<String> fields;
}

/// The server could not be reached or failed.
final class RegisterOffline extends RegisterOutcome {
  const RegisterOffline();
}

/// The server refused for now: too many attempts (429).
final class RegisterRateLimited extends RegisterOutcome {
  const RegisterRateLimited();
}

/// The name of the token created on a device of [platform].
String deviceNameFor(TargetPlatform platform) => switch (platform) {
  TargetPlatform.android => 'Comelo for Android',
  TargetPlatform.iOS => 'Comelo for iOS',
  _ => 'Comelo',
};

/// The least time between two fetches of the households and the settings.
const accountRefreshInterval = Duration(seconds: 30);

class SessionController extends Notifier<SessionState> {
  /// Clearing the token after a 401; a new token is written after it.
  Future<void> _clearing = Future.value();

  /// Changes when someone signs in or out, or the token is refused: an
  /// answer to a request started before belongs to a session that is over.
  int _generation = 0;

  /// The account data being stored, one write after the other; signing in
  /// or out waits for it.
  Future<void> _accountWrites = Future.value();

  @override
  SessionState build() => const SessionLoading();

  TokenStore get _tokens => ref.read(tokenStoreProvider);
  AccountApi get _api => ref.read(accountApiProvider);
  PantryStore get _store => ref.read(pantryStoreProvider);
  SyncScheduler get _scheduler => ref.read(syncSchedulerProvider);

  /// Reads the stored session at launch. With a token and the account on
  /// the device the person is signed in at once; the account, the
  /// households and the pantry are then refreshed from the server.
  ///
  /// Any unexpected error (storage, database) ends the wait: the person
  /// is then signed out, so the app never stays on the loading screen.
  Future<void> restore() async {
    try {
      await _restore();
    } catch (e, stack) {
      _logUnexpected('The stored session could not be read', e, stack);
      if (state is SessionLoading) state = const SignedOutState();
    }
  }

  Future<void> _restore() async {
    final token = await _tokens.read();
    if (token == null) {
      state = const SignedOutState();
      return;
    }
    final account = await _store.account();
    if (account != null) {
      state = SignedInState(account);
      unawaited(_refreshAndSync());
      return;
    }
    // The account was not stored when the token was issued: fetch it now.
    final AccountInfo me;
    try {
      me = await _api.me();
    } on UnauthenticatedFailure {
      await _tokens.clear();
      state = const SignedOutState(expired: true);
      return;
    } on ApiFailure catch (e) {
      // The token is kept: the next launch or sign-in tries again.
      _log('The account could not be fetched', e);
      state = const SignedOutState();
      return;
    }
    await _store.claimFor(me.userId);
    state = SignedInState(me);
    try {
      await _saveAccountData(me);
    } on ApiFailure catch (e) {
      _log('The account data could not be fetched', e);
    } catch (e, stack) {
      _logUnexpected('The account data could not be stored', e, stack);
    }
    _startSync();
  }

  /// Fetches and stores settings and households if the sign-in could not
  /// store them; called before every sync of all households.
  Future<void> ensureAccountData() {
    return _ensuring ??= _ensureAccountData().whenComplete(
      () => _ensuring = null,
    );
  }

  Future<void>? _ensuring;

  Future<void> _ensureAccountData() async {
    final current = state;
    if (current is! SignedInState) return;
    final generation = _generation;
    if (await _store.account() != null) return;
    try {
      await _saveAccountData(current.account);
    } on UnauthenticatedFailure {
      _unauthenticatedIn(generation);
    } on ApiFailure catch (e) {
      _log('The account data could not be fetched', e);
    }
  }

  /// Fetches settings and households again and replaces the stored ones,
  /// at most once every [accountRefreshInterval]; called when the app
  /// comes back to the foreground and on a pull.
  Future<void> refreshAccountData() {
    return _refreshing ??= _refreshAccountData().whenComplete(
      () => _refreshing = null,
    );
  }

  Future<void>? _refreshing;

  /// When the account data was last fetched and stored; a failed attempt
  /// does not count.
  DateTime? _accountFetchedAt;

  Future<void> _refreshAccountData() async {
    final current = state;
    if (current is! SignedInState) return;
    final now = ref.read(clockProvider)();
    final last = _accountFetchedAt;
    if (last != null && now.difference(last) < accountRefreshInterval) return;
    final generation = _generation;
    try {
      await _saveAccountData(current.account);
    } on UnauthenticatedFailure {
      _unauthenticatedIn(generation);
    } on ApiFailure catch (e) {
      _log('The account data could not be refreshed', e);
    } catch (e, stack) {
      _logUnexpected('The account data could not be refreshed', e, stack);
    }
  }

  Future<SignInOutcome> signIn(
    String email,
    String password, {
    String? twoFactorCode,
  }) async {
    final TokenGrant grant;
    try {
      grant = await _api.createToken(
        email,
        password,
        deviceNameFor(defaultTargetPlatform),
        twoFactorCode: twoFactorCode,
      );
    } on ValidationFailure catch (e) {
      if (twoFactorCode != null && e.fields.containsKey('two_factor_code')) {
        return const InvalidTwoFactorCode();
      }
      if (twoFactorCode == null && e.code == 'two_factor_required') {
        return const TwoFactorRequired();
      }
      return const InvalidCredentials();
    } on RateLimitedFailure {
      return const SignInRateLimited();
    } on ApiFailure {
      return const SignInOffline();
    }
    await _signedIn(grant);
    return const SignInSucceeded();
  }

  /// Creates the account and signs it in. With [invitationToken] the
  /// person also joins the household of the invitation, which lets them in
  /// when registration is closed.
  Future<RegisterOutcome> register(
    String name,
    String email,
    String password, {
    String? invitationToken,
  }) async {
    final TokenGrant grant;
    try {
      grant = await _api.register(
        name,
        email,
        password,
        deviceNameFor(defaultTargetPlatform),
        invitationToken: invitationToken,
      );
    } on ValidationFailure catch (e) {
      return RegisterInvalid(e.fields.keys.toSet());
    } on ServerFailure catch (e) {
      if (e.status == 403 && e.code == 'registration_closed') {
        return const RegistrationClosed();
      }
      return const RegisterOffline();
    } on RateLimitedFailure {
      return const RegisterRateLimited();
    } on ApiFailure {
      return const RegisterOffline();
    }
    await _signedIn(grant);
    return const Registered();
  }

  /// Revokes the token if the server is reachable, then removes the token
  /// and everything stored on the device.
  Future<void> signOut() async {
    _endGeneration();
    try {
      await _api.revokeToken();
    } on ApiFailure catch (e) {
      _log('The token could not be revoked', e);
    }
    // A write already started ends before the wipe; a later one is skipped.
    await _accountWrites;
    await _store.wipe();
    await _tokens.clear();
    _accountFetchedAt = null;
    ref.read(householdGoneNoticesProvider.notifier).clear();
    state = const SignedOutState();
  }

  /// The session the requests started now belong to; pass it back to
  /// [storeAccountChange] and [unauthenticatedIn].
  int get generation => _generation;

  /// Counts the account changes stored with [storeAccountChange]: account
  /// data fetched before the last one is older than what is stored.
  int _accountChanges = 0;

  /// Stores [account] and [settings], as the server answered a change made
  /// in [generation], after the account writes already started. Nothing is
  /// stored, and false is answered, if that session is over. Throws if the
  /// device cannot store them.
  Future<bool> storeAccountChange({
    AccountInfo? account,
    AppSettings? settings,
    required int generation,
  }) {
    final write = _accountWrites.then((_) async {
      if (generation != _generation) return false;
      if (account != null) {
        await _store.saveAccount(account, settings);
      } else if (settings != null) {
        await _store.saveSettings(settings);
      }
      _accountChanges++;
      final current = state;
      if (account != null &&
          current is SignedInState &&
          current.account.userId == account.userId) {
        state = SignedInState(account);
      }
      return true;
    });
    _accountWrites = write.then((_) {}, onError: (Object _) {});
    return write;
  }

  /// Counts the household changes stored with [storeHouseholdChange]: a
  /// list of households fetched before the last one is older than what is
  /// stored.
  int _householdChanges = 0;

  /// Stores [household], or removes the household [removedId], as the
  /// server answered a change made in [generation], after the account
  /// writes already started. Nothing is stored, and false is answered, if
  /// that session is over. Throws if the device cannot store it.
  Future<bool> storeHouseholdChange({
    HouseholdInfo? household,
    String? removedId,
    required int generation,
  }) {
    final write = _accountWrites.then((_) async {
      if (generation != _generation) return false;
      if (household != null) await _store.upsertHousehold(household);
      if (removedId != null) await _store.removeHousehold(removedId);
      _householdChanges++;
      return true;
    });
    _accountWrites = write.then((_) {}, onError: (Object _) {});
    return write;
  }

  /// A 401 to a request started in [generation]: it ends the session only
  /// if that is still the current one.
  void unauthenticatedIn(int generation) => _unauthenticatedIn(generation);

  /// The server refused the token: it is removed, the data of the person
  /// (queue included) stays until someone signs in.
  void onUnauthenticated() {
    if (state is! SignedInState) return;
    _endGeneration();
    _clearing = _clearing.then((_) => _tokens.clear());
    state = const SignedOutState(expired: true);
  }

  /// A 401 to a request started in [generation]: it ends the session only
  /// if that is still the current one.
  void _unauthenticatedIn(int generation) {
    if (generation == _generation) onUnauthenticated();
  }

  /// The requests and syncs running belong to a session that is over.
  void _endGeneration() {
    _generation++;
    _scheduler.stop();
    _scheduler.discardRunning();
  }

  Future<void> _signedIn(TokenGrant grant) async {
    _generation++;
    _scheduler.discardRunning();
    await _clearing;
    await _accountWrites;
    await _tokens.write(grant.token);
    await _store.claimFor(grant.account.userId);
    try {
      await _saveAccountData(grant.account);
    } on ApiFailure catch (e) {
      _log('The account data could not be fetched', e);
    }
    state = SignedInState(grant.account);
    _startSync();
  }

  /// Fetches settings and households and stores them with [account],
  /// unless the session changed while they were fetched. Account and
  /// settings are not stored if a change of them was stored after
  /// [changesSince] (by default, after this call began): what is stored is
  /// newer.
  Future<void> _saveAccountData(
    AccountInfo account, {
    int? changesSince,
  }) async {
    final generation = _generation;
    final changes = changesSince ?? _accountChanges;
    final householdChanges = _householdChanges;
    final settings = await _api.settings();
    final households = await _api.households();
    final write = _accountWrites.then((_) async {
      if (generation != _generation) return;
      if (changes == _accountChanges) {
        await _store.saveAccount(account, settings);
      }
      // A household changed here after the list was fetched: the list is
      // older than what is stored, and the next refresh brings it.
      if (householdChanges != _householdChanges) return;
      final removed = await _store.replaceHouseholds(households);
      _accountFetchedAt = ref.read(clockProvider)();
      ref.read(householdGoneNoticesProvider.notifier).stillMember([
        for (final h in households) h.id,
      ]);
      // Removed while the app was closed, or between two refreshes: told
      // as a sync that finds a household gone.
      final report = ref.read(reportSyncResultProvider);
      for (final household in removed) {
        report(SyncHouseholdGone(household.id, household.name));
      }
    });
    _accountWrites = write.then((_) {}, onError: (Object _) {});
    await write;
  }

  Future<void> _refreshAndSync() async {
    final generation = _generation;
    final changes = _accountChanges;
    try {
      final me = await _api.me();
      if (generation != _generation) return;
      final owner = await _store.ownerUserId();
      if (owner != me.userId) {
        // The token belongs to someone else than the stored data.
        await _store.claimFor(me.userId);
      }
      await _saveAccountData(me, changesSince: changes);
      if (generation != _generation) return;
      if (state is SignedInState && changes == _accountChanges) {
        state = SignedInState(me);
      }
    } on UnauthenticatedFailure {
      _unauthenticatedIn(generation);
      return;
    } on ApiFailure catch (e) {
      _log('The account could not be refreshed', e);
    } catch (e, stack) {
      _logUnexpected('The account could not be refreshed', e, stack);
    }
    if (generation == _generation && state is SignedInState) _startSync();
  }

  void _startSync() {
    unawaited(_scheduler.syncAll());
    _scheduler.start();
  }

  void _log(String message, ApiFailure failure) =>
      developer.log(message, name: 'comelo.session', error: failure);

  /// Logs only the type of [error]: its text could come from the secure
  /// storage, and must never carry the token.
  void _logUnexpected(String message, Object error, StackTrace stack) =>
      developer.log(
        '$message (${error.runtimeType})',
        name: 'comelo.session',
        stackTrace: stack,
      );
}
