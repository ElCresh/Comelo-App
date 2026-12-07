import 'dart:async';

import 'package:comelo/account/session.dart';
import 'package:comelo/account/settings_actions.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_session.dart';
import '../support/pantry_app.dart';
import '../support/settings_api.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late PantryStore store;
  late SettingsAccountApi api;
  late ProviderContainer container;
  late FakeSession session;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    await store.claimFor(pantryAccount.userId);
    await store.saveAccount(pantryAccount, pantrySettings);
    api = SettingsAccountApi();
    session = FakeSession(const SignedInState(pantryAccount));
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        accountApiProvider.overrideWithValue(api),
        sessionProvider.overrideWith(() => session),
        tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
        syncEngineProvider.overrideWithValue(SyncedEngine()),
      ],
    );
    container.read(sessionProvider);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  SettingsActions actions() => container.read(settingsActionsProvider);

  Future<AppSettings?> storedSettings() => store.watchSettings().first;

  group('saveSettings', () {
    test('stores the settings the server answers with', () async {
      final sent = pantrySettings.copyWith(timezone: 'Europe/Paris');
      final answered = sent.copyWith(timezone: 'Europe/Berlin');
      api.stored = (_) => answered;

      final outcome = await actions().saveSettings(sent);

      expect(outcome, isA<SettingsSaved>());
      expect(api.replaced.single.timezone, 'Europe/Paris');
      expect((await storedSettings())!.timezone, 'Europe/Berlin');
    });

    test('offline: nothing changes on the device', () async {
      api.failure = const NetworkFailure();

      final outcome = await actions().saveSettings(
        pantrySettings.copyWith(showcaseThresholdDays: 12),
      );

      expect(outcome, isA<SettingsOffline>());
      expect((await storedSettings())!.encode(), pantrySettings.encode());
    });

    test('a refused time zone is told for its field', () async {
      api.failure = const ValidationFailure(null, {
        'timezone': ['The timezone field must be a valid timezone.'],
      });

      final outcome = await actions().saveSettings(
        pantrySettings.copyWith(timezone: 'Mars/Olympus'),
      );

      expect(outcome, isA<SettingsInvalid>());
      expect((outcome as SettingsInvalid).fieldKeys, {
        'timezone': 'settingsErrorTimezone',
      });
      expect((await storedSettings())!.timezone, pantrySettings.timezone);
    });

    test('a server error is a failure, and nothing is stored', () async {
      api.failure = const ServerFailure(500, null);

      final outcome = await actions().saveSettings(
        pantrySettings.copyWith(appearance: 'dark'),
      );

      expect(outcome, isA<SettingsFailed>());
      expect((await storedSettings())!.appearance, pantrySettings.appearance);
    });

    test('a refused token ends the session', () async {
      api.failure = const UnauthenticatedFailure();

      final outcome = await actions().saveSettings(pantrySettings);

      expect(outcome, isA<SettingsFailed>());
      expect(container.read(sessionProvider), isA<SignedOutState>());
    });
  });

  group('saveAccount', () {
    test('stores the account and shows it in the session', () async {
      final outcome = await actions().saveAccount('Lucia', 'lucia@b.it');

      expect(outcome, isA<SettingsSaved>());
      final account = await store.account();
      expect(account!.name, 'Lucia');
      expect(account.email, 'lucia@b.it');
      // The settings stay.
      expect((await storedSettings())!.encode(), pantrySettings.encode());
      final state = container.read(sessionProvider) as SignedInState;
      expect(state.account.name, 'Lucia');
    });

    test('a refused email is told for its field', () async {
      api.failure = const ValidationFailure(null, {
        'email': ['The email has already been taken.'],
      });

      final outcome = await actions().saveAccount('Andrea', 'taken@b.it');

      expect((outcome as SettingsInvalid).fieldKeys, {
        'email': 'settingsErrorEmail',
      });
      expect((await store.account())!.email, pantryAccount.email);
    });

    test('offline: the account stays as it was', () async {
      api.failure = const NetworkFailure();

      final outcome = await actions().saveAccount('Lucia', 'lucia@b.it');

      expect(outcome, isA<SettingsOffline>());
      expect((await store.account())!.name, pantryAccount.name);
    });
  });

  group('inside the session', () {
    test('signing out while the account is saved stores nothing', () async {
      final gate = Completer<void>();
      api.gate = gate;
      final saving = actions().saveAccount('Lucia', 'lucia@b.it');
      await pumpEventQueue();

      await session.signOut();
      gate.complete();
      final outcome = await saving;

      expect(outcome, isA<SettingsFailed>());
      expect(await store.account(), isNull);
      expect(await store.ownerUserId(), isNull);
      expect(container.read(sessionProvider), isA<SignedOutState>());
    });

    test('signing out while the settings are saved stores nothing', () async {
      final gate = Completer<void>();
      api.gate = gate;
      final saving = actions().saveSettings(
        pantrySettings.copyWith(appearance: 'dark'),
      );
      await pumpEventQueue();

      await session.signOut();
      gate.complete();

      expect(await saving, isA<SettingsFailed>());
      expect(await storedSettings(), isNull);
    });

    test('a device that cannot store the answer is a failure', () async {
      await store.wipe();

      final outcome = await actions().saveSettings(pantrySettings);

      expect(outcome, isA<SettingsFailed>());
    });

    test('a 401 to a request of a past session keeps the new one', () async {
      final gate = Completer<void>();
      api.gate = gate;
      api.failure = const UnauthenticatedFailure();
      final saving = actions().saveSettings(pantrySettings);
      await pumpEventQueue();

      // The person signs out and in again while the request runs.
      await session.signOut();
      session.emit(const SignedInState(pantryAccount));
      gate.complete();

      expect(await saving, isA<SettingsFailed>());
      expect(container.read(sessionProvider), isA<SignedInState>());
    });
  });
}
