import 'dart:async';
import 'dart:ui' show Locale;

import 'package:comelo/account/session.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/engine/sync_scheduler.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_credentials.dart';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
const beach = 'aaaaaaaa-0000-4000-8000-000000000002';
const office = 'aaaaaaaa-0000-4000-8000-000000000003';

const anna = AccountInfo(userId: 1, name: 'Anna', email: 'anna@example.com');
const bruno = AccountInfo(userId: 2, name: 'Bruno', email: 'bruno@example.com');

const romeSettings = AppSettings(
  locale: 'it',
  timezone: 'Europe/Rome',
  showcaseThresholdDays: 3,
  notificationsEnabled: true,
  notificationTime: '18:00',
  notificationScope: 'due_soon',
  appearance: 'system',
);

HouseholdInfo household(String id, String name) => HouseholdInfo(
  id: id,
  name: name,
  role: 'owner',
  notificationsMuted: false,
  memberCount: 1,
);

PendingOperation operation(int n) => PendingOperation(
  id: '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}',
  type: 'place.create',
  occurredAt: '2026-12-07T10:00:00Z',
  data: {'name': 'Place $n', 'type': 'fridge'},
);

/// A server with one account per email; every call can be made to fail.
class _FakeAccountApi implements AccountApi {
  _FakeAccountApi(this.store);

  final PantryStore store;

  /// Thrown by every call when set.
  ApiFailure? failure;

  /// Thrown by `createToken` (and `register`) only, when set.
  ApiFailure? Function(String? twoFactorCode)? tokenFailure;

  /// Thrown by `settings` and `households` only, when set.
  ApiFailure? accountDataFailure;

  final Map<String, AccountInfo> accounts = {
    anna.email: anna,
    bruno.email: bruno,
  };
  final Map<int, List<HouseholdInfo>> householdsOf = {
    anna.userId: [household(home, 'Home'), household(beach, 'Beach')],
    bruno.userId: [household(office, 'Office')],
  };

  /// The user the last token was issued to.
  AccountInfo? current;
  int issued = 0;
  int revoked = 0;
  final List<String> deviceNames = [];

  /// The invitation token of each registration.
  final List<String?> invitationTokens = [];
  final List<String?> twoFactorCodes = [];

  /// The settings the server answers with.
  AppSettings settingsOnServer = romeSettings;
  int settingsCalls = 0;

  /// What the device stored when the settings were asked for.
  ({int? owner, int queued})? seenAtSettings;

  /// When set, the next call of `settings` waits for it before answering.
  Completer<void>? settingsGate;

  void _fail() {
    final f = failure;
    if (f != null) throw f;
  }

  TokenGrant _issue(AccountInfo account) {
    current = account;
    issued++;
    return TokenGrant(token: 'token-$issued', account: account);
  }

  @override
  Future<InstanceInfo> instance() async {
    _fail();
    return const InstanceInfo(
      registrationOpen: true,
      sourceUrl: 'https://github.com/ElCresh/Comelo-Web',
    );
  }

  @override
  Future<TokenGrant> createToken(
    String email,
    String password,
    String deviceName, {
    String? twoFactorCode,
  }) async {
    _fail();
    deviceNames.add(deviceName);
    twoFactorCodes.add(twoFactorCode);
    final f = tokenFailure?.call(twoFactorCode);
    if (f != null) throw f;
    return _issue(accounts[email]!);
  }

  @override
  Future<AccountInfo> updateMe({required String name, required String email}) =>
      throw UnimplementedError();

  @override
  Future<AppSettings> replaceSettings(AppSettings settings) =>
      throw UnimplementedError();

  @override
  Future<TokenGrant> register(
    String name,
    String email,
    String password,
    String deviceName, {
    String? invitationToken,
  }) async {
    _fail();
    deviceNames.add(deviceName);
    invitationTokens.add(invitationToken);
    final f = tokenFailure?.call(null);
    if (f != null) throw f;
    final account = AccountInfo(userId: 3, name: name, email: email);
    householdsOf[3] = [household(home, 'Casa mia')];
    return _issue(account);
  }

  @override
  Future<void> revokeToken() async {
    _fail();
    revoked++;
  }

  @override
  Future<AccountInfo> me() async {
    _fail();
    return current!;
  }

  @override
  Future<AppSettings> settings() async {
    final gate = settingsGate;
    if (gate != null) {
      settingsGate = null;
      await gate.future;
    }
    _fail();
    final f = accountDataFailure;
    if (f != null) throw f;
    settingsCalls++;
    seenAtSettings = (
      owner: await store.ownerUserId(),
      queued: (await store.pending(home)).length,
    );
    return settingsOnServer;
  }

  @override
  Future<List<HouseholdInfo>> households() async {
    _fail();
    final f = accountDataFailure;
    if (f != null) throw f;
    return householdsOf[current!.userId]!;
  }
}

/// Records what the session asks of the scheduler.
class _FakeScheduler implements SyncScheduler {
  int syncs = 0;
  int starts = 0;
  int stops = 0;

  @override
  Future<void> syncAll() async => syncs++;

  @override
  void requestSoon(String householdId) {}

  @override
  void start() => starts++;

  @override
  void stop() => stops++;

  @override
  void discardRunning() {}
}

/// A token store that cannot be read, as when the secure storage fails.
class _BrokenTokenStore implements TokenStore {
  @override
  Future<String?> read() async => throw StateError('storage unavailable');

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> clear() async {}
}

/// An engine whose every sync ends with [result], or with what [onSync]
/// answers when set.
class _FakeEngine implements SyncEngine {
  _FakeEngine(this.result);

  HouseholdSyncResult result;
  Future<HouseholdSyncResult> Function(String householdId)? onSync;
  final List<String> synced = [];

  @override
  Stream<List<OperationOutcome>> get outcomes => const Stream.empty();

  @override
  Future<HouseholdSyncResult> syncHousehold(String householdId) async {
    synced.add(householdId);
    return await onSync?.call(householdId) ?? result;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late PantryStore store;
  late MemoryTokenStore tokens;
  late _FakeAccountApi api;
  late _FakeScheduler scheduler;
  late ProviderContainer container;
  late DateTime now;

  ProviderContainer makeContainer({SyncEngine? engine}) {
    final c = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        databaseProvider.overrideWithValue(db),
        tokenStoreProvider.overrideWithValue(tokens),
        accountApiProvider.overrideWithValue(api),
        if (engine == null)
          syncSchedulerProvider.overrideWithValue(scheduler)
        else
          syncEngineProvider.overrideWithValue(engine),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  SessionController session() => container.read(sessionProvider.notifier);
  SessionState state() => container.read(sessionProvider);

  setUp(() {
    now = DateTime.utc(2026, 12, 7, 10);
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    tokens = MemoryTokenStore();
    api = _FakeAccountApi(store);
    scheduler = _FakeScheduler();
    container = makeContainer();
  });

  tearDown(() => db.close());

  group('sign in', () {
    test('stores the token, the account and the households', () async {
      expect(state(), isA<SessionLoading>());

      final outcome = await session().signIn(anna.email, kTestPassword);

      expect(outcome, isA<SignInSucceeded>());
      expect(await tokens.read(), 'token-1');
      expect((await store.account())?.userId, anna.userId);
      expect((await store.watchSettings().first)?.timezone, 'Europe/Rome');
      expect([
        for (final h in await store.watchHouseholds().first) h.id,
      ], unorderedEquals([home, beach]));
      final signedIn = state();
      expect(signedIn, isA<SignedInState>());
      expect((signedIn as SignedInState).account.email, anna.email);
      expect(scheduler.syncs, 1);
      expect(scheduler.starts, 1);
      expect(api.deviceNames, ['Comelo for Android']);
    });

    test('asks for the code when the account has two-factor', () async {
      api.tokenFailure = (code) => code == null
          ? const ValidationFailure('two_factor_required', {
              'two_factor_code': ['The two factor code is required.'],
            })
          : null;

      final first = await session().signIn(anna.email, kTestPassword);

      expect(first, isA<TwoFactorRequired>());
      expect(await tokens.read(), isNull);
      expect(await store.account(), isNull);
      expect(state(), isNot(isA<SignedInState>()));

      final second = await session().signIn(
        anna.email,
        kTestPassword,
        twoFactorCode: '123456',
      );

      expect(second, isA<SignInSucceeded>());
      expect(api.twoFactorCodes, [null, '123456']);
      expect(await tokens.read(), isNotNull);
      expect(state(), isA<SignedInState>());
    });

    test('a wrong code is an invalid code', () async {
      api.tokenFailure = (_) => const ValidationFailure(null, {
        'two_factor_code': ['The code is not valid.'],
      });

      final outcome = await session().signIn(
        anna.email,
        kTestPassword,
        twoFactorCode: '000000',
      );

      expect(outcome, isA<InvalidTwoFactorCode>());
      expect(await tokens.read(), isNull);
    });

    test('a wrong code answered with two_factor_required is invalid', () async {
      api.tokenFailure = (_) => const ValidationFailure('two_factor_required', {
        'two_factor_code': ['The code is not valid.'],
      });

      final outcome = await session().signIn(
        anna.email,
        kTestPassword,
        twoFactorCode: '000000',
      );

      expect(outcome, isA<InvalidTwoFactorCode>());
    });

    test('a wrong password is invalid credentials', () async {
      api.tokenFailure = (_) => const ValidationFailure(null, {
        'email': ['These credentials do not match our records.'],
      });

      final outcome = await session().signIn(anna.email, kTestPassword);

      expect(outcome, isA<InvalidCredentials>());
      expect(await tokens.read(), isNull);
      expect(await store.ownerUserId(), isNull);
    });

    test('no network and too many attempts are told apart', () async {
      api.failure = const NetworkFailure();
      expect(
        await session().signIn(anna.email, kTestPassword),
        isA<SignInOffline>(),
      );

      api.failure = const RateLimitedFailure(Duration(seconds: 30));
      expect(
        await session().signIn(anna.email, kTestPassword),
        isA<SignInRateLimited>(),
      );
      expect(await tokens.read(), isNull);
    });

    test('settings that cannot be fetched do not undo the sign-in', () async {
      api.accountDataFailure = const NetworkFailure();

      final outcome = await session().signIn(anna.email, kTestPassword);

      expect(outcome, isA<SignInSucceeded>());
      expect(await tokens.read(), 'token-1');
      expect(await store.ownerUserId(), anna.userId);
      expect(state(), isA<SignedInState>());
      expect(scheduler.starts, 1);
    });

    test(
      'account data missing after sign-in is fetched before a sync',
      () async {
        final engine = _FakeEngine(Synced(DateTime.utc(2026, 12, 7)));
        container = makeContainer(engine: engine);
        api.accountDataFailure = const NetworkFailure();

        await session().signIn(anna.email, kTestPassword);
        await pumpEventQueue();

        expect(await store.account(), isNull);
        expect(engine.synced, isEmpty);

        api.accountDataFailure = null;
        await container.read(syncSchedulerProvider).syncAll();

        expect((await store.account())?.userId, anna.userId);
        expect([
          for (final h in await store.watchHouseholds().first) h.id,
        ], unorderedEquals([home, beach]));
        expect(engine.synced, unorderedEquals([home, beach]));
        expect(state(), isA<SignedInState>());
      },
    );

    test('a 401 while fetching missing account data signs out', () async {
      api.accountDataFailure = const NetworkFailure();
      await session().signIn(anna.email, kTestPassword);

      api.accountDataFailure = const UnauthenticatedFailure();
      await session().ensureAccountData();
      await pumpEventQueue();

      expect((state() as SignedOutState).expired, isTrue);
      expect(await tokens.read(), isNull);
    });
  });

  group('refresh of the account data', () {
    test('picks up households and settings changed on the server', () async {
      await session().signIn(anna.email, kTestPassword);
      api.householdsOf[anna.userId] = [
        household(home, 'Home'),
        household(beach, 'Beach'),
        household(office, 'Office'),
      ];
      api.settingsOnServer = const AppSettings(
        locale: 'it',
        timezone: 'America/New_York',
        showcaseThresholdDays: 10,
        notificationsEnabled: true,
        notificationTime: '18:00',
        notificationScope: 'due_soon',
        appearance: 'system',
      );
      now = now.add(accountRefreshInterval);

      await session().refreshAccountData();

      expect([
        for (final h in await store.watchHouseholds().first) h.id,
      ], unorderedEquals([home, beach, office]));
      final settings = await store.watchSettings().first;
      expect(settings?.timezone, 'America/New_York');
      expect(settings?.showcaseThresholdDays, 10);
    });

    test('asks the server at most once every 30 s', () async {
      await session().signIn(anna.email, kTestPassword);
      expect(api.settingsCalls, 1);

      now = now.add(const Duration(seconds: 29));
      await session().refreshAccountData();
      expect(api.settingsCalls, 1);

      now = now.add(const Duration(seconds: 1));
      await session().refreshAccountData();
      expect(api.settingsCalls, 2);

      await session().refreshAccountData();
      expect(api.settingsCalls, 2);
    });

    test('tells of a household removed on the server', () async {
      final results = <HouseholdSyncResult>[];
      container.listen(
        syncResultsProvider,
        (_, next) => next.whenData(results.add),
      );
      await session().signIn(anna.email, kTestPassword);
      api.householdsOf[anna.userId] = [household(home, 'Home')];
      now = now.add(accountRefreshInterval);

      await session().refreshAccountData();
      await pumpEventQueue();

      final gone = results.whereType<SyncHouseholdGone>().single;
      expect((gone.householdId, gone.householdName), (beach, 'Beach'));
    });

    test('offline keeps what is stored', () async {
      await session().signIn(anna.email, kTestPassword);
      api.failure = const NetworkFailure();
      now = now.add(accountRefreshInterval);

      await session().refreshAccountData();

      expect(state(), isA<SignedInState>());
      expect(await store.watchHouseholds().first, hasLength(2));
    });

    test('a 401 signs out', () async {
      await session().signIn(anna.email, kTestPassword);
      api.failure = const UnauthenticatedFailure();
      now = now.add(accountRefreshInterval);

      await session().refreshAccountData();
      await pumpEventQueue();

      expect((state() as SignedOutState).expired, isTrue);
    });

    test('a failed attempt offline does not count for the 30 s', () async {
      await session().signIn(anna.email, kTestPassword);
      now = now.add(accountRefreshInterval);
      api.failure = const NetworkFailure();
      await session().refreshAccountData();

      api.failure = null;
      await session().refreshAccountData();

      expect(api.settingsCalls, 2);
    });

    test('a refresh running while signing out writes nothing after', () async {
      await session().signIn(anna.email, kTestPassword);
      final gate = Completer<void>();
      api.settingsGate = gate;
      now = now.add(accountRefreshInterval);
      final refresh = session().refreshAccountData();
      await pumpEventQueue();

      await session().signOut();
      gate.complete();
      await refresh;

      expect(state(), isA<SignedOutState>());
      expect(await store.ownerUserId(), isNull);
      expect(await store.account(), isNull);
      expect(await store.watchHouseholds().first, isEmpty);
    });

    test('a late 401 does not sign out a new session', () async {
      await session().signIn(anna.email, kTestPassword);
      final gate = Completer<void>();
      api.settingsGate = gate;
      now = now.add(accountRefreshInterval);
      final refresh = session().refreshAccountData();
      await pumpEventQueue();

      // Another request found the token refused; the person signs in again.
      session().onUnauthenticated();
      await session().signIn(anna.email, kTestPassword);
      expect(await tokens.read(), 'token-2');

      // Only now the refresh started with the old token is refused.
      api.failure = const UnauthenticatedFailure();
      gate.complete();
      await refresh;
      await pumpEventQueue();
      api.failure = null;

      expect(state(), isA<SignedInState>());
      expect(await tokens.read(), 'token-2');
    });

    test('a refresh begun before a settings change does not undo it', () async {
      await session().signIn(anna.email, kTestPassword);
      final gate = Completer<void>();
      api.settingsGate = gate;
      now = now.add(accountRefreshInterval);
      final refresh = session().refreshAccountData();
      await pumpEventQueue();

      final saved = romeSettings.copyWith(timezone: 'Asia/Tokyo');
      final stored = await session().storeAccountChange(
        account: const AccountInfo(userId: 1, name: 'Anna B', email: 'b@x.it'),
        settings: saved,
        generation: session().generation,
      );
      gate.complete();
      await refresh;

      expect(stored, isTrue);
      expect((await store.watchSettings().first)!.timezone, 'Asia/Tokyo');
      expect((await store.account())!.name, 'Anna B');
      expect((state() as SignedInState).account.name, 'Anna B');
      // The households fetched are stored all the same.
      expect(await store.watchHouseholds().first, hasLength(2));
    });

    test('an account change of a past session is not stored', () async {
      await session().signIn(anna.email, kTestPassword);
      final generation = session().generation;
      await session().signOut();

      final stored = await session().storeAccountChange(
        account: anna,
        settings: romeSettings,
        generation: generation,
      );

      expect(stored, isFalse);
      expect(await store.account(), isNull);
    });

    test('does nothing while signed out', () async {
      await session().restore();

      await session().refreshAccountData();

      expect(api.settingsCalls, 0);
    });
  });

  group('register', () {
    test('201 signs the person in', () async {
      final outcome = await session().register(
        'Carla',
        'carla@example.com',
        kTestPassword,
      );

      expect(outcome, isA<Registered>());
      expect(await tokens.read(), 'token-1');
      expect((await store.account())?.email, 'carla@example.com');
      expect(
        [for (final h in await store.watchHouseholds().first) h.name],
        ['Casa mia'],
      );
      expect(state(), isA<SignedInState>());
      expect(scheduler.syncs, 1);
      expect(api.deviceNames, ['Comelo for Android']);
    });

    test('sends the token of the invitation', () async {
      final outcome = await session().register(
        'Carla',
        'carla@example.com',
        kTestPassword,
        invitationToken: 'Zk3vQ9tLw2XbN7cRfY4m',
      );

      expect(outcome, isA<Registered>());
      expect(api.invitationTokens, ['Zk3vQ9tLw2XbN7cRfY4m']);
    });

    test('without an invitation no token is sent', () async {
      await session().register('Carla', 'carla@example.com', kTestPassword);

      expect(api.invitationTokens, [null]);
    });

    test('403 registration_closed', () async {
      api.tokenFailure = (_) => const ServerFailure(403, 'registration_closed');

      final outcome = await session().register(
        'Carla',
        'carla@example.com',
        kTestPassword,
      );

      expect(outcome, isA<RegistrationClosed>());
      expect(await tokens.read(), isNull);
    });

    test('422 carries the fields', () async {
      const fields = {
        'email': ['The email has already been taken.'],
        'password': ['The password must be at least 8 characters.'],
      };
      api.tokenFailure = (_) => const ValidationFailure(null, fields);

      final outcome = await session().register(
        'Carla',
        'anna@example.com',
        kTestPassword,
      );

      expect(outcome, isA<RegisterInvalid>());
      expect((outcome as RegisterInvalid).fields, {'email', 'password'});
      expect(await tokens.read(), isNull);
    });

    test('no network', () async {
      api.failure = const NetworkFailure();

      expect(
        await session().register('Carla', 'carla@example.com', kTestPassword),
        isA<RegisterOffline>(),
      );
    });

    test('429 is too many attempts, not offline', () async {
      api.tokenFailure = (_) => const RateLimitedFailure(Duration(seconds: 60));

      expect(
        await session().register('Carla', 'carla@example.com', kTestPassword),
        isA<RegisterRateLimited>(),
      );
      expect(await tokens.read(), isNull);
    });
  });

  group('after a 401', () {
    Future<void> signedOutWithQueue() async {
      await session().signIn(anna.email, kTestPassword);
      await store.enqueue(home, operation(1));
      await store.enqueue(home, operation(2));

      session().onUnauthenticated();
      await pumpEventQueue();

      final expired = state();
      expect(expired, isA<SignedOutState>());
      expect((expired as SignedOutState).expired, isTrue);
      expect(await tokens.read(), isNull);
      expect(scheduler.stops, 1);
      expect(await store.pending(home), hasLength(2));
    }

    test('the same person signing in again keeps the queue', () async {
      await signedOutWithQueue();

      await session().signIn(anna.email, kTestPassword);

      expect(api.seenAtSettings, (owner: anna.userId, queued: 2));
      expect(
        [for (final op in await store.pending(home)) op.id],
        [operation(1).id, operation(2).id],
      );
      expect(state(), isA<SignedInState>());
    });

    test('someone else signing in finds an empty database', () async {
      await signedOutWithQueue();

      await session().signIn(bruno.email, kTestPassword);

      // Already empty, and owned by the new person, before their data came.
      expect(api.seenAtSettings, (owner: bruno.userId, queued: 0));
      expect(await store.pending(home), isEmpty);
      expect((await store.account())?.userId, bruno.userId);
      expect(
        [for (final h in await store.watchHouseholds().first) h.id],
        [office],
      );
    });

    test(
      'a household removed meanwhile waits to be told after signing in again',
      () async {
        await signedOutWithQueue();
        api.householdsOf[anna.userId] = [household(home, 'Home')];

        await session().signIn(anna.email, kTestPassword);

        // No screen listened yet: the notice is kept for the home screen.
        final waiting = container.read(householdGoneNoticesProvider);
        expect(
          [for (final g in waiting) (g.householdId, g.householdName)],
          [(beach, 'Beach')],
        );
      },
    );

    test('a household rejoined and removed again is told again', () async {
      await session().signIn(anna.email, kTestPassword);
      final notices = container.read(householdGoneNoticesProvider.notifier);

      api.householdsOf[anna.userId] = [household(home, 'Home')];
      now = now.add(accountRefreshInterval);
      await session().refreshAccountData();
      expect(notices.take(), hasLength(1));

      api.householdsOf[anna.userId] = [
        household(home, 'Home'),
        household(beach, 'Beach'),
      ];
      now = now.add(accountRefreshInterval);
      await session().refreshAccountData();
      api.householdsOf[anna.userId] = [household(home, 'Home')];
      now = now.add(accountRefreshInterval);
      await session().refreshAccountData();

      expect([for (final g in notices.take()) g.householdId], [beach]);
    });

    test('a late 401 from a sync does not sign out a new session', () async {
      final engine = _FakeEngine(Synced(DateTime.utc(2026, 12, 7)));
      container = makeContainer(engine: engine);
      await session().signIn(anna.email, kTestPassword);
      await pumpEventQueue();

      final late401 = Completer<HouseholdSyncResult>();
      engine.onSync = (_) => late401.future;
      final sync = container.read(syncSchedulerProvider).syncAll();
      await pumpEventQueue();

      session().onUnauthenticated();
      engine.onSync = null;
      await session().signIn(anna.email, kTestPassword);
      late401.complete(const SyncSignedOut());
      await sync;
      await pumpEventQueue();

      expect(state(), isA<SignedInState>());
      expect(await tokens.read(), 'token-2');
    });

    test('a 401 from a sync signs the person out', () async {
      container = makeContainer(engine: _FakeEngine(const SyncSignedOut()));
      final results = <HouseholdSyncResult>[];
      container.listen(
        syncResultsProvider,
        (_, next) => next.whenData(results.add),
      );

      await session().signIn(anna.email, kTestPassword);
      await pumpEventQueue();

      final expired = state();
      expect(expired, isA<SignedOutState>());
      expect((expired as SignedOutState).expired, isTrue);
      expect(await tokens.read(), isNull);
      expect((await store.account())?.userId, anna.userId);
      expect(results, isNotEmpty);
      expect(results.first, isA<SyncSignedOut>());
    });
  });

  group('sign out', () {
    test('clears data and token even without network', () async {
      await session().signIn(anna.email, kTestPassword);
      await store.enqueue(home, operation(1));
      api.failure = const NetworkFailure();

      await session().signOut();

      expect(state(), isA<SignedOutState>());
      expect((state() as SignedOutState).expired, isFalse);
      expect(await tokens.read(), isNull);
      expect(await store.ownerUserId(), isNull);
      expect(await store.pending(home), isEmpty);
      expect(await store.watchHouseholds().first, isEmpty);
      expect(scheduler.stops, 1);
    });

    test('revokes the token when the server is reachable', () async {
      await session().signIn(anna.email, kTestPassword);

      await session().signOut();

      expect(api.revoked, 1);
      expect(await tokens.read(), isNull);
    });
  });

  group('restore', () {
    test('with a token but no account, offline, keeps the token', () async {
      await tokens.write('token-saved');
      api.failure = const NetworkFailure();

      await session().restore();

      expect(state(), isA<SignedOutState>());
      expect((state() as SignedOutState).expired, isFalse);
      expect(await tokens.read(), 'token-saved');
    });

    test('with a token but no account, a 401 clears the token', () async {
      await tokens.write('token-saved');
      api.failure = const UnauthenticatedFailure();

      await session().restore();

      expect((state() as SignedOutState).expired, isTrue);
      expect(await tokens.read(), isNull);
    });

    test('with a token but no account, online, signs in', () async {
      await tokens.write('token-saved');
      api.current = anna;

      await session().restore();

      expect((state() as SignedInState).account.userId, anna.userId);
      expect((await store.account())?.userId, anna.userId);
      expect(scheduler.starts, 1);
    });

    test('with a token and local data, without network', () async {
      await store.claimFor(anna.userId);
      await store.saveAccount(anna, romeSettings);
      await store.replaceHouseholds([household(home, 'Home')]);
      await tokens.write('token-saved');
      api.failure = const NetworkFailure();

      await session().restore();

      final restored = state();
      expect(restored, isA<SignedInState>());
      expect((restored as SignedInState).account.userId, anna.userId);
      await pumpEventQueue();
      expect(state(), isA<SignedInState>());
      expect(await tokens.read(), 'token-saved');
      expect(scheduler.starts, 1);
    });

    test('without a token', () async {
      await session().restore();

      expect(state(), isA<SignedOutState>());
      expect((state() as SignedOutState).expired, isFalse);
    });

    test('refreshes the account in the background', () async {
      await store.claimFor(anna.userId);
      await store.saveAccount(anna, romeSettings);
      await tokens.write('token-saved');
      api.current = const AccountInfo(
        userId: 1,
        name: 'Anna Maria',
        email: 'anna@example.com',
      );

      await session().restore();
      await pumpEventQueue();

      expect((state() as SignedInState).account.name, 'Anna Maria');
      expect((await store.account())?.name, 'Anna Maria');
      expect([
        for (final h in await store.watchHouseholds().first) h.id,
      ], unorderedEquals([home, beach]));
      expect(scheduler.syncs, 1);
      expect(scheduler.starts, 1);
    });

    test(
      'an unexpected error while reading falls back to signed out',
      () async {
        container = ProviderContainer(
          overrides: [
            databaseProvider.overrideWithValue(db),
            tokenStoreProvider.overrideWithValue(_BrokenTokenStore()),
            accountApiProvider.overrideWithValue(api),
            syncSchedulerProvider.overrideWithValue(scheduler),
          ],
        );
        addTearDown(container.dispose);

        await session().restore();

        expect(state(), isA<SignedOutState>());
        expect((state() as SignedOutState).expired, isFalse);
        expect(scheduler.starts, 0);
      },
    );

    test('a database that cannot be read falls back to signed out', () async {
      await tokens.write('token-saved');
      await db.close();

      await session().restore();

      expect(state(), isA<SignedOutState>());
      expect(scheduler.starts, 0);
    });

    test('a household removed while the app was closed is told', () async {
      await store.claimFor(anna.userId);
      await store.saveAccount(anna, romeSettings);
      await store.replaceHouseholds([
        household(home, 'Home'),
        household(office, 'Seaside'),
      ]);
      await store.enqueue(office, operation(1));
      await tokens.write('token-saved');
      api.current = anna;
      final results = <HouseholdSyncResult>[];
      container.listen(
        syncResultsProvider,
        (_, next) => next.whenData(results.add),
      );

      await session().restore();
      await pumpEventQueue();

      final gone = results.whereType<SyncHouseholdGone>().toList();
      expect(
        [for (final g in gone) (g.householdId, g.householdName)],
        [(office, 'Seaside')],
      );
      expect(await store.pending(office), isEmpty);
      expect([
        for (final h in await store.watchHouseholds().first) h.id,
      ], unorderedEquals([home, beach]));
    });

    test('a revoked token found while refreshing signs out', () async {
      await store.claimFor(anna.userId);
      await store.saveAccount(anna, romeSettings);
      await tokens.write('token-saved');
      api.failure = const UnauthenticatedFailure();

      await session().restore();
      await pumpEventQueue();

      expect((state() as SignedOutState).expired, isTrue);
      expect(await tokens.read(), isNull);
      expect(await store.account(), isNotNull);
    });
  });

  test('the instance is read from the server', () async {
    final instance = await container.read(instanceProvider.future);

    expect(instance.registrationOpen, isTrue);
  });

  test('device names', () {
    expect(deviceNameFor(TargetPlatform.android), 'Comelo for Android');
    expect(deviceNameFor(TargetPlatform.iOS), 'Comelo for iOS');
    expect(deviceNameFor(TargetPlatform.linux), 'Comelo');
  });

  test('the API speaks Italian only to Italian devices', () {
    expect(apiLanguageFor(const Locale('it', 'IT')), 'it');
    expect(apiLanguageFor(const Locale('es')), 'en');
    expect(apiLanguageFor(const Locale('en', 'US')), 'en');
  });
}
