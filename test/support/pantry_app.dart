// The app signed in on one household, over a database in memory, for the
// widget tests of the pantry screens.

import 'dart:async';

import 'package:comelo/account/session.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/app.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_notifications.dart';
import 'fake_session.dart';

const pantryHome = 'aaaaaaaa-0000-4000-8000-000000000001';

const pantryAccount = AccountInfo(userId: 1, name: 'Andrea', email: 'a@b.it');

const pantrySettings = AppSettings(
  locale: 'en',
  timezone: 'Europe/Rome',
  showcaseThresholdDays: 5,
  notificationsEnabled: false,
  notificationTime: '07:30',
  notificationScope: 'threshold',
  appearance: 'light',
);

/// An engine that never reaches a server: every sync ends well.
class SyncedEngine implements SyncEngine {
  final _outcomes = StreamController<List<OperationOutcome>>.broadcast();

  @override
  Stream<List<OperationOutcome>> get outcomes => _outcomes.stream;

  @override
  Future<HouseholdSyncResult> syncHousehold(String householdId) async =>
      Synced(DateTime.utc(2026, 12, 7));

  @override
  Future<void> dispose() async {}
}

class PantryAccountApi implements AccountApi {
  PantryAccountApi([this.storedSettings = pantrySettings]);

  /// What the server answers for the settings.
  final AppSettings storedSettings;

  @override
  Future<InstanceInfo> instance() async => const InstanceInfo(
    registrationOpen: true,
    sourceUrl: 'https://example.org/src',
  );

  @override
  Future<TokenGrant> createToken(
    String email,
    String password,
    String deviceName, {
    String? twoFactorCode,
  }) => throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<void> revokeToken() async {}

  @override
  Future<AccountInfo> me() async => pantryAccount;

  @override
  Future<AppSettings> settings() async => storedSettings;

  @override
  Future<List<HouseholdInfo>> households() async => const [
    HouseholdInfo(
      id: pantryHome,
      name: 'Home',
      role: 'owner',
      notificationsMuted: false,
      memberCount: 1,
    ),
  ];
}

/// Lets the database answer, then the screen draw what it answered.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

/// The home screen of [pantryHome], whose server state is [state] at
/// cursor 1, on 7 December 2026 at 11:00 in Rome. [engine] makes the sync
/// engine over the store; by default every sync ends well. The screen is
/// drawn in the light of [brightness]; with [wholeApp] the whole app is
/// started instead, following the device and the [settings] of the account.
/// [home] replaces the home screen when the whole app is not started; [api]
/// replaces the account calls; [households] the households stored. The
/// notifications of the system are [notifications], by default ones that
/// are allowed and only recorded.
class PantryApp {
  late AppDatabase db;
  late PantryStore store;
  late FakeNotificationPlatform notifications;

  Future<void> start(
    WidgetTester tester,
    SyncState state, {
    Locale locale = const Locale('en'),
    double scale = 1,
    Size size = const Size(390, 844),
    SyncEngine Function(PantryStore store)? engine,
    List<Override> overrides = const [],
    Brightness brightness = Brightness.light,
    AppSettings settings = pantrySettings,
    bool wholeApp = false,
    Widget home = const HomeScreen(),
    AccountApi? api,
    List<HouseholdInfo>? households,
    FakeNotificationPlatform? notifications,
  }) async {
    this.notifications = notifications ?? FakeNotificationPlatform();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      db = AppDatabase(NativeDatabase.memory());
      store = PantryStore(db);
      await store.claimFor(pantryAccount.userId);
      await store.saveAccount(pantryAccount, settings);
      final stored = households ?? await PantryAccountApi().households();
      await store.replaceHouseholds(stored);
      if (stored.any((h) => h.id == pantryHome)) {
        await store.replaceServerState(pantryHome, state, 1);
      }
    });
    final tokens = MemoryTokenStore();
    await tester.runAsync(() => tokens.write('token-saved'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sessionProvider.overrideWith(
            () => FakeSession(const SignedInState(pantryAccount)),
          ),
          syncEngineProvider.overrideWithValue(
            engine?.call(store) ?? SyncedEngine(),
          ),
          accountApiProvider.overrideWithValue(
            api ?? PantryAccountApi(settings),
          ),
          tokenStoreProvider.overrideWithValue(tokens),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 7, 10)),
          notificationPlatformProvider.overrideWithValue(this.notifications),
          ...overrides,
        ],
        child: wholeApp
            ? const ComeloApp()
            : MaterialApp(
                theme: comeloTheme(brightness),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: home,
              ),
      ),
    );
    await settle(tester);
  }

  /// The operations waiting to be sent.
  Future<List<PendingOperation>> queued(WidgetTester tester) async =>
      (await tester.runAsync(() => store.stateAndQueue(pantryHome)))!.queue;

  /// Takes the screen down and closes the database, so no stream or timer
  /// is left waiting.
  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await tester.runAsync(db.close);
  }
}
