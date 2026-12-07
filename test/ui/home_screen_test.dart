import 'package:comelo/account/session.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/screens/household_picker_screen.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/household_label.dart';
import 'package:comelo/ui/widgets/showcase_shelf.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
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

  @override
  Stream<List<OperationOutcome>> get outcomes => const Stream.empty();

  @override
  Future<HouseholdSyncResult> syncHousehold(String householdId) async {
    synced.add(householdId);
    return await onSync?.call(householdId) ?? Synced(DateTime.utc(2026, 12, 7));
  }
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

  Future<void> seed(
    WidgetTester tester, {
    List<HouseholdInfo> households = const [],
  }) => tester.runAsync(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    await store.claimFor(_account.userId);
    await store.saveAccount(_account, _settings);
    await store.replaceHouseholds(households);
    for (final h in households) {
      await store.replaceServerState(
        h.id,
        h.id == home ? homeState() : seasideState(),
        1,
      );
    }
  });

  Future<void> start(
    WidgetTester tester, {
    List<HouseholdInfo>? households,
    Locale locale = const Locale('en'),
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await seed(tester, households: households ?? [household(home, 'Home')]);
    engine = _FakeEngine();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sessionProvider.overrideWith(
            () => FakeSession(const SignedInState(_account)),
          ),
          syncEngineProvider.overrideWithValue(engine),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 7, 10)),
        ],
        child: MaterialApp(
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

  testHome('without households the screen says so', (tester) async {
    await start(tester, households: const []);
    expect(find.text('You are not part of any household yet.'), findsOneWidget);
  });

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

      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(find.byType(HouseholdPickerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testHome('no overflow without households in ${locale.languageCode}', (
      tester,
    ) async {
      await start(tester, households: const [], locale: locale, scale: 2);
      expect(tester.takeException(), isNull);
    });
  }
}
