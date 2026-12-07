import 'dart:async';

import 'package:comelo/account/session.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/app.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/auth/welcome_screen.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/screens/household_picker_screen.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/household_label.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/paper_sheet.dart';
import 'package:comelo/ui/widgets/showcase_shelf.dart';
import 'package:comelo/ui/widgets/sync_status.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../support/fake_session.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
const seaside = 'aaaaaaaa-0000-4000-8000-000000000002';

const _account = AccountInfo(userId: 1, name: 'Andrea', email: 'a@b.it');

const _settings = AppSettings(
  locale: 'en',
  timezone: 'Europe/Rome',
  showcaseThresholdDays: 5,
  notificationsEnabled: false,
  notificationTime: '07:30',
  notificationScope: 'threshold',
  appearance: 'light',
);

extension on AppSettings {
  AppSettings copyWithThreshold(int days) => AppSettings(
    locale: locale,
    timezone: timezone,
    showcaseThresholdDays: days,
    notificationsEnabled: notificationsEnabled,
    notificationTime: notificationTime,
    notificationScope: notificationScope,
    appearance: appearance,
  );

  AppSettings copyWithTimezone(String zone) => AppSettings(
    locale: locale,
    timezone: zone,
    showcaseThresholdDays: showcaseThresholdDays,
    notificationsEnabled: notificationsEnabled,
    notificationTime: notificationTime,
    notificationScope: notificationScope,
    appearance: appearance,
  );
}

HouseholdInfo household(String id, String name) => HouseholdInfo(
  id: id,
  name: name,
  role: 'owner',
  notificationsMuted: false,
  memberCount: 1,
);

ProductRow product(int n, String name) => ProductRow(
  id: id(n),
  barcode: null,
  name: name,
  brand: null,
  packageDescription: null,
  shape: null,
  resolvedShape: 'jar',
  typicalShelfLifeDays: null,
  openedShelfLifeDays: null,
);

ItemRow item(int n, int productId, String expiry, {int count = 1}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: id(1),
  count: count,
  expiryDate: expiry,
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: false,
  createdAt: '2026-12-01T08:00:${n.toString().padLeft(2, '0')}Z',
);

/// Today is 7 December 2026 in Rome. With a threshold of 5 days the yogurt
/// and the ricotta are on the shelf, the butter (6 days) is not.
SyncState homeState() => SyncState(
  places: [PlaceRow(id: id(1), name: 'Fridge', type: 'fridge', position: 0)],
  products: [
    product(10, 'Yogurt'),
    product(11, 'Ricotta'),
    product(12, 'Butter'),
  ],
  items: [
    item(20, 10, '2026-12-09', count: 2),
    item(21, 11, '2026-12-11'),
    item(22, 12, '2026-12-13'),
  ],
);

SyncState seasideState() => SyncState(
  places: [PlaceRow(id: id(1), name: 'Fridge', type: 'fridge', position: 0)],
  products: [product(10, 'Mussels')],
  items: [item(30, 10, '2026-12-08')],
);

/// An engine that answers every sync with [result], or with what [onSync]
/// returns, and records the households synced.
class _FakeEngine implements SyncEngine {
  final List<String> synced = [];
  Future<HouseholdSyncResult> Function(String householdId)? onSync;

  final _outcomes = StreamController<List<OperationOutcome>>.broadcast();

  @override
  Stream<List<OperationOutcome>> get outcomes => _outcomes.stream;

  /// Tells the outcomes of a request, as the engine does after one.
  void tell(List<OperationOutcome> outcomes) => _outcomes.add(outcomes);

  @override
  Future<HouseholdSyncResult> syncHousehold(String householdId) async {
    synced.add(householdId);
    return await onSync?.call(householdId) ?? Synced(DateTime.utc(2026, 12, 7));
  }

  @override
  Future<void> dispose() async {}
}

/// The active household, whose first [failures] reads fail.
class _FlakyActiveHousehold extends ActiveHouseholdController {
  static int failures = 0;

  @override
  Stream<HouseholdInfo?> build() {
    if (failures > 0) {
      failures--;
      return Stream.error(StateError('households unavailable'));
    }
    return super.build();
  }
}

/// A server whose households and settings can change between two calls.
class _FakeAccountApi implements AccountApi {
  _FakeAccountApi(this.householdsOnServer);

  List<HouseholdInfo> householdsOnServer;
  AppSettings settingsOnServer = _settings;

  /// Every call of `settings` fails as without network.
  bool offline = false;
  int settingsCalls = 0;
  int revoked = 0;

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
  Future<void> revokeToken() async => revoked++;

  @override
  Future<AccountInfo> me() async => _account;

  @override
  Future<AppSettings> settings() async {
    if (offline) throw const NetworkFailure();
    settingsCalls++;
    return settingsOnServer;
  }

  @override
  Future<List<HouseholdInfo>> households() async => householdsOnServer;
}

/// Lets the database answer, then the screen draw what it answered.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);

  late AppDatabase db;
  late PantryStore store;
  late _FakeEngine engine;
  late _FakeAccountApi api;
  late MemoryTokenStore tokens;
  late DateTime now;
  late FakeSession session;

  Future<void> seed(
    WidgetTester tester, {
    List<HouseholdInfo> households = const [],
    List<PendingOperation> queued = const [],
    SyncState? homeServer,
  }) => tester.runAsync(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    await store.claimFor(_account.userId);
    await store.saveAccount(_account, _settings);
    await store.replaceHouseholds(households);
    for (final h in households) {
      await store.replaceServerState(
        h.id,
        h.id == home ? homeServer ?? homeState() : seasideState(),
        1,
      );
    }
    for (final op in queued) {
      await store.enqueue(home, op);
    }
  });

  Future<void> start(
    WidgetTester tester, {
    List<HouseholdInfo>? households,
    Locale locale = const Locale('en'),
    double scale = 1,
    bool wholeApp = false,
    List<PendingOperation> queued = const [],
    SessionState signedIn = const SignedInState(_account),
    SyncState? homeServer,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final stored = households ?? [household(home, 'Home')];
    await seed(
      tester,
      households: stored,
      queued: queued,
      homeServer: homeServer,
    );
    engine = _FakeEngine();
    api = _FakeAccountApi(stored);
    tokens = MemoryTokenStore();
    await tester.runAsync(() => tokens.write('token-saved'));
    now = DateTime.utc(2026, 12, 7, 10);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sessionProvider.overrideWith(() => session = FakeSession(signedIn)),
          syncEngineProvider.overrideWithValue(engine),
          accountApiProvider.overrideWithValue(api),
          tokenStoreProvider.overrideWithValue(tokens),
          clockProvider.overrideWithValue(() => now),
          ...overrides,
        ],
        child: wholeApp
            ? const ComeloApp()
            : MaterialApp(
                theme: comeloTheme(),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: const HomeScreen(),
              ),
      ),
    );
    await settle(tester);
  }

  /// The question is a sheet of paper with raised buttons.
  Finder onSignOutSheet(String label) => find.descendant(
    of: find.byType(PaperSheet),
    matching: find.widgetWithText(ComeloRaisedButton, label),
  );

  Future<void> confirmSignOut(WidgetTester tester) async {
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(PaperSheet), findsOneWidget);
    await tester.tap(onSignOutSheet('Sign out'));
    await settle(tester);
  }

  Future<void> expectSignedOut(WidgetTester tester) async {
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    final (account, households, token) = (await tester.runAsync(
      () async => (
        await store.account(),
        await store.watchHouseholds().first,
        await tokens.read(),
      ),
    ))!;
    expect(account, isNull);
    expect(households, isEmpty);
    expect(token, isNull);
    expect(api.revoked, 1);
  }

  /// A widget test that ends by taking the screen down and closing the
  /// database, so no stream of the database is left waiting.
  void testHome(String description, WidgetTesterCallback body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
      await tester.runAsync(db.close);
    });
  }

  Finder onShelf(String text) => find.descendant(
    of: find.byType(ShowcaseShelf),
    matching: find.text(text),
  );

  testHome('the shelf shows the active household with its threshold', (
    tester,
  ) async {
    await start(tester);

    expect(onShelf('Yogurt'), findsOneWidget);
    expect(onShelf('Ricotta'), findsOneWidget);
    expect(onShelf('Butter'), findsNothing);
    // On the pad the butter is there, with the rest of the pantry.
    expect(find.text('Butter'), findsOneWidget);
    // The two yogurts are one row of the pad.
    expect(find.textContaining('2 packs', findRichText: true), findsOneWidget);
  });

  testHome('with one household there is no household picker', (tester) async {
    await start(tester);
    expect(find.byTooltip('Change household'), findsNothing);
  });

  testHome('with two households the picker changes the shown one', (
    tester,
  ) async {
    await start(
      tester,
      households: [household(home, 'Home'), household(seaside, 'Seaside')],
    );
    expect(onShelf('Yogurt'), findsOneWidget);

    await tester.tap(find.byTooltip('Change household'));
    await settle(tester);
    expect(find.byType(HouseholdPickerScreen), findsOneWidget);
    final active = tester.widget<HouseholdLabel>(
      find.widgetWithText(HouseholdLabel, 'Home'),
    );
    expect(active.active, isTrue);
    expect(find.text('In use'), findsOneWidget);

    await tester.tap(find.widgetWithText(HouseholdLabel, 'Seaside'));
    await settle(tester);
    expect(find.byType(HouseholdPickerScreen), findsNothing);
    expect(onShelf('Mussels'), findsOneWidget);
    expect(onShelf('Yogurt'), findsNothing);
    final saved = await tester.runAsync(
      () => store.preference(activeHouseholdKey),
    );
    expect(saved, seaside);
  });

  testHome('the first household by name is shown by default', (tester) async {
    await start(
      tester,
      households: [household(seaside, 'Seaside'), household(home, 'Home')],
    );
    expect(onShelf('Yogurt'), findsOneWidget);
  });

  testHome('an operation in the queue shows without the network', (
    tester,
  ) async {
    await start(tester);
    expect(onShelf('Yogurt'), findsOneWidget);

    await tester.runAsync(
      () => store.enqueue(
        home,
        PendingOperation(
          id: id(90),
          type: 'item.consume',
          occurredAt: '2026-12-07T10:00:00Z',
          data: {'item_id': id(20), 'count': 2},
        ),
      ),
    );
    await settle(tester);

    expect(onShelf('Yogurt'), findsNothing);
    expect(onShelf('Ricotta'), findsOneWidget);
    expect(engine.synced, isEmpty);
  });

  testHome('pulling the shelf down syncs every household', (tester) async {
    await start(tester);
    expect(engine.synced, isEmpty);

    await tester.fling(find.byType(ShowcaseShelf), const Offset(0, 300), 1000);
    await settle(tester);

    expect(engine.synced, [home]);
  });

  testHome('a household gone shows the notice and the next one', (
    tester,
  ) async {
    await start(
      tester,
      households: [household(home, 'Home'), household(seaside, 'Seaside')],
    );
    engine.onSync = (householdId) async {
      if (householdId != home) return Synced(DateTime.utc(2026, 12, 7));
      await store.removeHousehold(home);
      return const SyncHouseholdGone(home, 'Home');
    };

    await tester.fling(find.byType(ShowcaseShelf), const Offset(0, 300), 1000);
    await settle(tester);

    expect(find.text('You are no longer a member of Home.'), findsOneWidget);
    expect(onShelf('Mussels'), findsOneWidget);
    // Only one household is left: nothing to choose.
    expect(find.byTooltip('Change household'), findsNothing);
  });

  testHome('a household gone told before the screen shows is not lost', (
    tester,
  ) async {
    // Signing in again after a 401 stores the households before the
    // session is signed in: the notice comes before the home screen.
    await start(
      tester,
      households: [household(home, 'Home')],
      wholeApp: true,
      signedIn: const SignedOutState(expired: true),
    );
    expect(find.byType(WelcomeScreen), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(WelcomeScreen)),
    );

    container.read(reportSyncResultProvider)(
      const SyncHouseholdGone(seaside, 'Seaside'),
    );
    session.emit(const SignedInState(_account));
    await settle(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('You are no longer a member of Seaside.'), findsOneWidget);
  });

  testHome('a household gone is told once, from a refresh and a sync', (
    tester,
  ) async {
    await start(
      tester,
      households: [household(home, 'Home'), household(seaside, 'Seaside')],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    );
    // The refresh finds the household gone, then its sync answers 404.
    container.read(reportSyncResultProvider)(
      const SyncHouseholdGone(seaside, 'Seaside'),
    );
    container.read(reportSyncResultProvider)(
      const SyncHouseholdGone(seaside, null),
    );
    await settle(tester);
    expect(find.text('You are no longer a member of Seaside.'), findsOneWidget);

    // Once the first snack bar is gone, no second one follows.
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.byType(SnackBar), findsNothing);
  });

  testHome('coming back to the foreground syncs', (tester) async {
    await start(tester);

    void move(List<AppLifecycleState> states) {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
    }

    move(const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await tester.pump();
    expect(engine.synced, isEmpty);
    move(const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await settle(tester);

    expect(engine.synced, [home]);
  });

  Future<void> pull(WidgetTester tester, Finder from) async {
    await tester.fling(from, const Offset(0, 300), 1000);
    await settle(tester);
  }

  void move(WidgetTester tester, List<AppLifecycleState> states) {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  Future<void> backToForeground(WidgetTester tester) async {
    move(tester, const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await tester.pump();
    move(tester, const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await settle(tester);
  }

  testHome('a household added on the server shows after a pull', (
    tester,
  ) async {
    await start(tester);
    expect(find.byTooltip('Change household'), findsNothing);

    api.householdsOnServer = [
      household(home, 'Home'),
      household(seaside, 'Seaside'),
    ];
    await pull(tester, find.byType(ShowcaseShelf));

    expect(find.byTooltip('Change household'), findsOneWidget);
    expect(engine.synced, unorderedEquals([home, seaside]));
  });

  testHome('a household removed on the server is told after a pull', (
    tester,
  ) async {
    await start(
      tester,
      households: [household(home, 'Home'), household(seaside, 'Seaside')],
    );

    api.householdsOnServer = [household(home, 'Home')];
    await pull(tester, find.byType(ShowcaseShelf));

    expect(find.text('You are no longer a member of Seaside.'), findsOneWidget);
    expect(find.byTooltip('Change household'), findsNothing);
  });

  testHome('a threshold changed on the server is used after a pull', (
    tester,
  ) async {
    await start(tester);
    expect(onShelf('Ricotta'), findsOneWidget);

    api.settingsOnServer = _settings.copyWithThreshold(2);
    await pull(tester, find.byType(ShowcaseShelf));

    expect(onShelf('Yogurt'), findsOneWidget);
    expect(onShelf('Ricotta'), findsNothing);
  });

  testHome('a time zone changed on the server is used on return', (
    tester,
  ) async {
    await start(tester);
    // 10:00 UTC is 11:00 in Rome: the yogurt is due in two days.
    expect(find.text('Tomorrow'), findsNothing);

    // 10:00 UTC is midnight of the next day at UTC+14.
    api.settingsOnServer = _settings.copyWithTimezone('Pacific/Kiritimati');
    await backToForeground(tester);

    expect(find.text('Tomorrow'), findsWidgets);
  });

  testHome('a product without name and barcode shows as unnamed', (
    tester,
  ) async {
    final state = homeState();
    await start(
      tester,
      homeServer: SyncState(
        places: state.places,
        products: [
          ProductRow(
            id: id(10),
            barcode: null,
            name: null,
            brand: null,
            packageDescription: null,
            shape: null,
            resolvedShape: 'jar',
            typicalShelfLifeDays: null,
            openedShelfLifeDays: null,
          ),
        ],
        items: [item(20, 10, '2026-12-09')],
      ),
    );

    expect(onShelf('No name'), findsOneWidget);
  });

  testHome('households that cannot be read say so, and can be retried', (
    tester,
  ) async {
    _FlakyActiveHousehold.failures = 1;
    await start(
      tester,
      overrides: [
        activeHouseholdProvider.overrideWith(_FlakyActiveHousehold.new),
      ],
    );

    expect(find.text('The pantry could not be read.'), findsOneWidget);
    expect(onShelf('Yogurt'), findsNothing);

    await tester.tap(find.text('Try again'));
    await settle(tester);

    expect(find.text('The pantry could not be read.'), findsNothing);
    expect(onShelf('Yogurt'), findsOneWidget);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    testHome('no overflow at text scale 2 when the households cannot be read '
        'in ${locale.languageCode}', (tester) async {
      _FlakyActiveHousehold.failures = 1;
      await start(
        tester,
        locale: locale,
        scale: 2,
        overrides: [
          activeHouseholdProvider.overrideWith(_FlakyActiveHousehold.new),
        ],
      );

      final l10n = await AppLocalizations.delegate.load(locale);
      expect(find.text(l10n.pantryLoadFailed), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testHome('the dates change at midnight of the account with the app open', (
    tester,
  ) async {
    await start(tester);
    // 11:00 in Rome: the yogurt is due in two days.
    expect(find.text('Tomorrow'), findsNothing);

    // 23:00 UTC is midnight in Rome; nothing is synced or pulled.
    now = DateTime.utc(2026, 12, 7, 23);
    await tester.pump(const Duration(hours: 12, minutes: 59));
    expect(find.text('Tomorrow'), findsNothing);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();

    expect(find.text('Tomorrow'), findsWidgets);
  });

  testHome('the dates move on when the app comes back after midnight', (
    tester,
  ) async {
    await start(tester);
    api.offline = true;
    expect(find.text('Tomorrow'), findsNothing);

    // Asleep from 11:00 to past midnight in Rome: the timer, which does not
    // count the sleep, has not fired, and offline nothing is stored.
    now = DateTime.utc(2026, 12, 7, 23, 30);
    await backToForeground(tester);

    expect(find.text('Tomorrow'), findsWidgets);

    // The timer is armed again from 00:30: the next midnight is 23.5 h on.
    now = DateTime.utc(2026, 12, 8, 23);
    await tester.pump(const Duration(hours: 23, minutes: 29));
    expect(find.text('Today'), findsNothing);
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(find.text('Today'), findsWidgets);
  });

  testHome('the account data is asked at most once every 30 s', (tester) async {
    await start(tester);

    await backToForeground(tester);
    expect(api.settingsCalls, 1);

    now = now.add(const Duration(seconds: 10));
    await pull(tester, find.byType(ShowcaseShelf));
    await backToForeground(tester);
    expect(api.settingsCalls, 1);

    now = now.add(const Duration(seconds: 20));
    await backToForeground(tester);
    expect(api.settingsCalls, 2);
  });

  testHome('without households a pull finds a household joined', (
    tester,
  ) async {
    await start(tester, households: const []);
    expect(find.text('You are not part of any household yet.'), findsOneWidget);

    api.householdsOnServer = [household(home, 'Home')];
    await pull(tester, find.text('You are not part of any household yet.'));

    expect(find.text('You are not part of any household yet.'), findsNothing);
    expect(find.byType(ShowcaseShelf), findsOneWidget);
    expect(engine.synced, [home]);
  });

  testHome('the menu signs out after asking, and nothing is left', (
    tester,
  ) async {
    await start(tester, wholeApp: true);

    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    await tester.tap(find.text('Sign out'));
    await settle(tester);
    expect(find.text('Sign out?'), findsOneWidget);
    await confirmSignOut(tester);

    await expectSignedOut(tester);
  });

  testHome('cancelling the sign out keeps everything', (tester) async {
    await start(tester, wholeApp: true);

    await tester.tap(find.byTooltip('Menu'));
    await settle(tester);
    await tester.tap(find.text('Sign out'));
    await settle(tester);
    await tester.tap(onSignOutSheet('Cancel'));
    await settle(tester);

    expect(find.byType(PaperSheet), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(onShelf('Yogurt'), findsOneWidget);
    expect(await tester.runAsync(store.account), isNotNull);
    expect(api.revoked, 0);
  });

  testHome('with two households the bar has the picker and the menu', (
    tester,
  ) async {
    await start(
      tester,
      households: [household(home, 'Home'), household(seaside, 'Seaside')],
    );
    expect(find.byTooltip('Change household'), findsOneWidget);
    expect(find.byTooltip('Menu'), findsOneWidget);
  });

  testHome('without households the person can sign out', (tester) async {
    await start(tester, households: const [], wholeApp: true);

    await tester.tap(find.text('Sign out'));
    await settle(tester);
    await confirmSignOut(tester);

    await expectSignedOut(tester);
  });

  testHome('without households the screen says so', (tester) async {
    await start(tester, households: const []);
    expect(find.text('You are not part of any household yet.'), findsOneWidget);
  });

  Future<void> setLastSyncedAt(
    WidgetTester tester,
    String householdId,
    DateTime at,
  ) => tester.runAsync(
    () => (db.update(db.households)..where((h) => h.id.equals(householdId)))
        .write(HouseholdsCompanion(lastSyncedAt: Value(at.toIso8601String()))),
  );

  testHome('a notice of an operation queued before a restart shows', (
    tester,
  ) async {
    // Consumed offline, then the app was closed: the operation is in the
    // queue of the database the new run opens.
    final consume = PendingOperation(
      id: id(90),
      type: 'item.consume',
      occurredAt: '2026-12-07T09:00:00Z',
      data: {'item_id': id(20), 'count': 2},
    );
    await start(tester, queued: [consume]);

    engine.tell([
      OperationOutcome(
        operationId: consume.id,
        status: OperationStatus.reduced,
        reason: 'insufficient_count',
      ),
    ]);
    await settle(tester);

    expect(
      find.text(
        'Fewer packages were left than that: the others had already been taken.',
      ),
      findsOneWidget,
    );
  });

  testHome('the notices of one request show together, once each', (
    tester,
  ) async {
    await start(tester);

    engine.tell([
      for (final n in [91, 92])
        OperationOutcome(
          operationId: id(n),
          status: OperationStatus.rejected,
          reason: 'unknown_item',
        ),
      OperationOutcome(
        operationId: id(93),
        status: OperationStatus.rejected,
        reason: 'same_place',
      ),
    ]);
    await settle(tester);

    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text(
        'This product is no longer in the pantry.\nIt is already in that place.',
      ),
      findsOneWidget,
    );
  });

  testHome('the bar tells when the household is not synced', (tester) async {
    await start(tester);
    expect(find.byType(SyncStatus), findsNothing);

    await setLastSyncedAt(
      tester,
      home,
      now.subtract(const Duration(minutes: 5)),
    );
    engine.onSync = (_) async => const SyncOffline();
    await pull(tester, find.byType(ShowcaseShelf));
    expect(find.text('Not synced · 5 min ago'), findsOneWidget);

    engine.onSync = null;
    await tester.tap(find.byType(SyncStatus));
    await settle(tester);
    expect(engine.synced, [home, home]);
    expect(find.byType(SyncStatus), findsNothing);
  });

  testHome('the bar shows the status of the active household only', (
    tester,
  ) async {
    await start(
      tester,
      households: [household(home, 'Home'), household(seaside, 'Seaside')],
    );
    engine.onSync = (householdId) async => householdId == home
        ? Synced(DateTime.utc(2026, 12, 7))
        : const SyncOffline();
    await pull(tester, find.byType(ShowcaseShelf));
    expect(find.byType(SyncStatus), findsNothing);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    testHome(
      'no overflow at text scale 2 with the status in ${locale.languageCode}',
      (tester) async {
        await start(
          tester,
          households: [household(home, 'Home'), household(seaside, 'Seaside')],
          locale: locale,
          scale: 2,
        );
        await setLastSyncedAt(
          tester,
          home,
          now.subtract(const Duration(days: 12)),
        );
        engine.onSync = (_) async => const SyncOffline();
        await pull(tester, find.byType(ShowcaseShelf));

        final l10n = await AppLocalizations.delegate.load(locale);
        expect(find.byType(SyncStatus), findsOneWidget);
        // The whole text shows, at the scale asked for.
        final text = find.text(
          l10n.notSyncedFor(syncAge(l10n, const Duration(days: 12))),
        );
        expect(text, findsOneWidget);
        final paragraph = tester.renderObject<RenderParagraph>(text);
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(paragraph.textScaler, const TextScaler.linear(2));
        expect(find.byTooltip(l10n.changeHousehold), findsOneWidget);
        expect(find.byTooltip(l10n.menu), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final locale in const [Locale('en'), Locale('it')]) {
    testHome('no overflow at text scale 2 in ${locale.languageCode}', (
      tester,
    ) async {
      await start(
        tester,
        households: [household(home, 'Home'), household(seaside, 'Seaside')],
        locale: locale,
        scale: 2,
      );
      expect(tester.takeException(), isNull);

      final l10n = await AppLocalizations.delegate.load(locale);
      await tester.tap(find.byTooltip(l10n.menu));
      await settle(tester);
      expect(find.text(l10n.signOut), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(l10n.signOut));
      await settle(tester);
      expect(find.text(l10n.signOutQuestion), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(onSignOutSheet(l10n.cancel));
      await settle(tester);

      await tester.tap(find.byTooltip(l10n.changeHousehold));
      await settle(tester);
      expect(find.byType(HouseholdPickerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testHome('no overflow without households in ${locale.languageCode}', (
      tester,
    ) async {
      await start(tester, households: const [], locale: locale, scale: 2);
      expect(tester.takeException(), isNull);

      final l10n = await AppLocalizations.delegate.load(locale);
      expect(find.text(l10n.householdCreateFirst), findsOneWidget);
      await tester.ensureVisible(find.text(l10n.signOut));
      await settle(tester);
      await tester.tap(find.text(l10n.signOut));
      await settle(tester);
      expect(find.text(l10n.signOutQuestion), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
