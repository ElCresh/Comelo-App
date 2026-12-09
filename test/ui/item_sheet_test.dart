import 'dart:async';

import 'package:comelo/account/session.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/data/shown_state.dart';
import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/screens/move_sheet.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/confirm_sheet.dart';
import 'package:comelo/ui/widgets/count_stepper.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/note_pad.dart';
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

final fridge = id(1);
final freezer = id(2);
final pantry = id(3);

ProductRow product(
  int n,
  String name, {
  int? openedShelfLifeDays,
  int? unitsPerPackage,
  String shape = 'jar',
  String? package,
}) => ProductRow(
  id: id(n),
  barcode: null,
  name: name,
  brand: null,
  packageDescription: package,
  shape: null,
  resolvedShape: shape,
  typicalShelfLifeDays: null,
  openedShelfLifeDays: openedShelfLifeDays,
  unitsPerPackage: unitsPerPackage,
);

ItemRow item(
  int n,
  int productId,
  String expiry, {
  int count = 1,
  String? openedOn,
  int? openedShelfLifeDays,
  bool countsPieces = false,
}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: fridge,
  count: count,
  expiryDate: expiry,
  expiryMonthOnly: false,
  openedOn: openedOn,
  openedShelfLifeDays: openedShelfLifeDays,
  closed: false,
  createdAt: '2026-12-01T08:00:${n.toString().padLeft(2, '0')}Z',
  countsPieces: countsPieces,
);

/// Today is 7 December 2026 in Rome; the shelf shows 5 days ahead. The
/// yogurt is a row of 3 packages (items 20 and 21), the milk an opened
/// package, the butter a single one; the Greek yogurt is not on the shelf.
SyncState state({
  List<ItemRow>? yogurts,
  ItemRow? milk,
  List<ProductRow> moreProducts = const [],
  List<ItemRow> moreItems = const [],
}) => SyncState(
  places: [
    PlaceRow(id: fridge, name: 'Fridge', type: 'fridge', position: 0),
    PlaceRow(id: freezer, name: 'Freezer', type: 'freezer', position: 1),
    PlaceRow(id: pantry, name: 'Pantry', type: 'pantry', position: 2),
  ],
  products: [
    product(10, 'Yogurt', openedShelfLifeDays: 3),
    product(11, 'Milk'),
    product(12, 'Butter'),
    product(13, 'Greek yogurt'),
    ...moreProducts,
  ],
  items: [
    ...yogurts ??
        [item(20, 10, '2026-12-09', count: 2), item(21, 10, '2026-12-09')],
    milk ??
        item(
          22,
          11,
          '2026-12-19',
          openedOn: '2026-12-05',
          openedShelfLifeDays: 3,
        ),
    item(23, 12, '2026-12-10'),
    item(24, 13, '2026-12-30'),
    ...moreItems,
  ],
);

class _FakeEngine implements SyncEngine {
  final _outcomes = StreamController<List<OperationOutcome>>.broadcast();

  @override
  Stream<List<OperationOutcome>> get outcomes => _outcomes.stream;

  @override
  Future<HouseholdSyncResult> syncHousehold(String householdId) async =>
      Synced(DateTime.utc(2026, 12, 7));

  @override
  Future<void> dispose() async {}
}

class _FakeAccountApi implements AccountApi {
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
  Future<AccountInfo> me() async => _account;

  @override
  Future<AppSettings> settings() async => _settings;

  @override
  Future<List<HouseholdInfo>> households() async => const [
    HouseholdInfo(
      id: home,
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

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);

  late AppDatabase db;
  late PantryStore store;

  Future<void> start(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double scale = 1,
    Size size = const Size(390, 844),
    bool evening = false,
    Widget home_ = const HomeScreen(),
    SyncState? initial,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      db = AppDatabase(NativeDatabase.memory());
      store = PantryStore(db);
      await store.claimFor(_account.userId);
      await store.saveAccount(_account, _settings);
      await store.replaceHouseholds(await _FakeAccountApi().households());
      await store.replaceServerState(home, initial ?? state(), 1);
    });
    final tokens = MemoryTokenStore();
    await tester.runAsync(() => tokens.write('token-saved'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sessionProvider.overrideWith(
            () => FakeSession(const SignedInState(_account)),
          ),
          syncEngineProvider.overrideWithValue(_FakeEngine()),
          accountApiProvider.overrideWithValue(_FakeAccountApi()),
          tokenStoreProvider.overrideWithValue(tokens),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 7, 10)),
          ...overrides,
        ],
        child: MaterialApp(
          theme: comeloTheme(evening ? Brightness.dark : Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: home_,
        ),
      ),
    );
    await settle(tester);
  }

  /// A widget test that ends by taking the screen down and closing the
  /// database, so no stream or timer is left waiting.
  void testSheet(String description, WidgetTesterCallback body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(Duration.zero);
      await tester.runAsync(db.close);
    });
  }

  Future<List<PendingOperation>> queued(WidgetTester tester) async =>
      (await tester.runAsync(() => store.stateAndQueue(home)))!.queue;

  Finder onShelf(String text) => find.descendant(
    of: find.byType(ShowcaseShelf),
    matching: find.text(text),
  );

  Finder onPad(String text) =>
      find.descendant(of: find.byType(NotePad), matching: find.text(text));

  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(ItemSheet), matching: finder);

  Finder button(String label) => find.widgetWithText(ComeloRaisedButton, label);

  Finder splitLink() => find.byKey(const ValueKey('item-split'));

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openFromPad(WidgetTester tester, String name) =>
      tapAndSettle(tester, onPad(name));

  final confirmButton = find.byKey(const ValueKey('confirm-sheet-confirm'));

  String counterValue(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('count-value'))).data!;

  testSheet('a row of 1 has no counter, and Used up consumes it', (
    tester,
  ) async {
    await start(tester);

    // Two taps from the main screen: the package, then the action.
    await tapAndSettle(tester, onShelf('Butter'));
    expect(find.byType(ItemSheet), findsOneWidget);
    expect(find.byType(CountStepper), findsNothing);

    await tapAndSettle(tester, button('Used up'));

    expect(find.byType(ItemSheet), findsNothing);
    final ops = await queued(tester);
    expect(ops, hasLength(1));
    expect(ops.single.type, 'item.consume');
    expect(ops.single.data, {'item_id': id(23), 'count': 1});
  });

  testSheet('a row of 3: the counter goes from 1 to 3, no further', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));

    expect(find.byType(CountStepper), findsOneWidget);
    expect(counterValue(tester), '1');
    expect(
      find.text('Applies to Used up, Thrown away, Move and Delete'),
      findsOneWidget,
    );
    final more = find.byKey(const ValueKey('count-more'));
    final less = find.byKey(const ValueKey('count-less'));
    await tester.tap(less);
    await tester.pump();
    expect(counterValue(tester), '1');
    for (var i = 0; i < 4; i++) {
      await tester.tap(more);
      await tester.pump();
    }
    expect(counterValue(tester), '3');
    await tester.tap(less);
    await tester.pump();
    expect(counterValue(tester), '2');

    await tapAndSettle(tester, button('Thrown away'));
    expect(find.byType(ConfirmSheet), findsOneWidget);
    expect(await queued(tester), isEmpty);
    await tapAndSettle(tester, confirmButton);

    expect(find.byType(ItemSheet), findsNothing);
    final ops = await queued(tester);
    expect(ops.single.type, 'item.discard');
    expect(ops.single.data, {'item_id': id(20), 'count': 2});
  });

  testSheet('Thrown away asks first and says how many packages', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    await tester.tap(find.byKey(const ValueKey('count-more')));
    await tester.pump();

    await tapAndSettle(tester, button('Thrown away'));
    expect(find.text('Throw this product away?'), findsOneWidget);
    expect(
      find.text('Mark 2 packages of Yogurt as thrown away.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ComeloRaisedButton, 'Throw away'), findsOne);

    await tapAndSettle(tester, button('Cancel'));
    expect(find.byType(ConfirmSheet), findsNothing);
    expect(find.byType(ItemSheet), findsOneWidget);
    expect(await queued(tester), isEmpty);

    // The item sheet is still usable.
    await tapAndSettle(tester, button('Used up'));
    expect((await queued(tester)).single.type, 'item.consume');
  });

  testSheet('Thrown away of one package says it in the singular', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Butter'));
    await tapAndSettle(tester, button('Thrown away'));

    expect(
      find.text('Mark 1 package of Butter as thrown away.'),
      findsOneWidget,
    );
  });

  testSheet('Thrown away does nothing when the confirm sheet is dismissed', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Butter'));
    await tapAndSettle(tester, button('Thrown away'));
    expect(find.byType(ConfirmSheet), findsOneWidget);

    await tester.tapAt(const Offset(195, 20));
    await settle(tester);

    expect(find.byType(ConfirmSheet), findsNothing);
    expect(find.byType(ItemSheet), findsOneWidget);
    expect(await queued(tester), isEmpty);
  });

  testSheet('an opened package has no Use some and shows its opening', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Milk'));

    expect(inSheet(button('Used up')), findsOneWidget);
    expect(inSheet(button('Thrown away')), findsOneWidget);
    expect(inSheet(button('Move')), findsOneWidget);
    expect(inSheet(button('Edit')), findsOneWidget);
    expect(inSheet(button('Use some')), findsNothing);
    expect(inSheet(find.text('Opened on December 5')), findsOneWidget);
    expect(
      inSheet(
        find.text(
          'Keeps 3 days once opened: expires on December 8 '
          '(unopened: December 19).',
        ),
      ),
      findsOneWidget,
    );
  });

  testSheet('an opened package whose printed date comes first expires then', (
    tester,
  ) async {
    await start(tester);
    // Opened on 5 December, keeps 30 days: the printed 10 December is
    // earlier, so it is the expiry.
    await tester.runAsync(
      () => store.replaceServerState(
        home,
        state(
          milk: item(
            22,
            11,
            '2026-12-10',
            openedOn: '2026-12-05',
            openedShelfLifeDays: 30,
          ),
        ),
        2,
      ),
    );
    await settle(tester);
    await tapAndSettle(tester, onShelf('Milk'));

    expect(
      inSheet(find.text('Keeps 30 days once opened: expires on December 10.')),
      findsOneWidget,
    );
    expect(inSheet(find.textContaining('January')), findsNothing);
  });

  testSheet('Use some asks the shelf life once opened, then opens one', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    await tapAndSettle(tester, button('Use some'));

    // Proposed from the product, and editable.
    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    expect(field, findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, '3');
    await tester.enterText(field, '5');
    await tester.pump();
    await tapAndSettle(tester, find.text('Open it'));

    expect(find.byType(ItemSheet), findsNothing);
    final ops = await queued(tester);
    expect(ops.single.type, 'item.open');
    expect(ops.single.data['item_id'], id(20));
    expect(ops.single.data['opened_on'], '2026-12-07');
    expect(ops.single.data['opened_shelf_life_days'], 5);
  });

  testSheet('Use some refuses a shelf life of 0 days', (tester) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    await tapAndSettle(tester, button('Use some'));

    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, '0');
    await tester.pump();
    await tapAndSettle(tester, find.text('Open it'));

    expect(find.text('From 1 to 3650 days.'), findsOneWidget);
    expect(await queued(tester), isEmpty);
  });

  testSheet('Use some refuses more than 3650 days and text', (tester) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    await tapAndSettle(tester, button('Use some'));

    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    for (final text in ['999999999', '3651', 'abc']) {
      await tester.enterText(field, text);
      await tester.pump();
      await tapAndSettle(tester, find.text('Open it'));
      expect(find.text('From 1 to 3650 days.'), findsOneWidget);
    }
    expect(await queued(tester), isEmpty);
  });

  testSheet('Move lists the other places and moves the counter', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    await tester.tap(find.byKey(const ValueKey('count-more')));
    await tester.pump();
    await tapAndSettle(tester, button('Move'));

    expect(find.byType(ItemSheet), findsNothing);
    expect(find.byType(MoveSheet), findsOneWidget);
    expect(find.byKey(ValueKey('move-to-$freezer')), findsOneWidget);
    expect(find.byKey(ValueKey('move-to-$pantry')), findsOneWidget);
    expect(find.byKey(ValueKey('move-to-$fridge')), findsNothing);
    expect(counterValue(tester), '2');

    // The third tap moves at once and closes the sheet.
    await tapAndSettle(tester, find.byKey(ValueKey('move-to-$freezer')));

    expect(find.byType(MoveSheet), findsNothing);
    final ops = await queued(tester);
    expect(ops.single.type, 'item.move');
    expect(ops.single.data['item_id'], id(20));
    expect(ops.single.data['count'], 2);
    expect(ops.single.data['place_id'], freezer);
  });

  testSheet('Delete asks for confirmation and removes the counter', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    await tester.tap(find.byKey(const ValueKey('count-more')));
    await tester.pump();

    final delete = find.text('Delete (added by mistake)');
    await tapAndSettle(tester, delete);
    expect(find.byType(ConfirmSheet), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Delete this product?'), findsOneWidget);
    expect(
      find.text(
        'Delete Yogurt only if you added it by mistake. '
        'This cannot be undone.',
      ),
      findsOneWidget,
    );
    await tapAndSettle(tester, button('Cancel'));
    expect(find.byType(ItemSheet), findsOneWidget);
    expect(await queued(tester), isEmpty);

    await tapAndSettle(tester, delete);
    await tapAndSettle(tester, confirmButton);

    expect(find.byType(ItemSheet), findsNothing);
    final ops = await queued(tester);
    expect(ops.single.type, 'item.remove');
    expect(ops.single.data, {'item_id': id(20), 'count': 2});
  });

  testSheet('searching the pantry filters the shelf and the pad', (
    tester,
  ) async {
    await start(tester);
    expect(onShelf('Milk'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'yog');
    await settle(tester);

    expect(onShelf('Yogurt'), findsOneWidget);
    expect(onShelf('Milk'), findsNothing);
    expect(onShelf('Butter'), findsNothing);
    expect(onPad('Yogurt'), findsOneWidget);
    expect(onPad('Greek yogurt'), findsOneWidget);
    expect(onPad('Butter'), findsNothing);

    await openFromPad(tester, 'Greek yogurt');
    expect(inSheet(find.text('Greek yogurt')), findsOneWidget);
  });

  testSheet('a sync that shrinks the row limits the counter', (tester) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    final more = find.byKey(const ValueKey('count-more'));
    await tester.tap(more);
    await tester.pump();
    await tester.tap(more);
    await tester.pump();
    expect(counterValue(tester), '3');

    // Elsewhere two packages were used: the oldest item is gone.
    await tester.runAsync(
      () => store.replaceServerState(
        home,
        state(yogurts: [item(21, 10, '2026-12-09')]),
        2,
      ),
    );
    await settle(tester);

    expect(find.byType(ItemSheet), findsOneWidget);
    expect(find.byType(CountStepper), findsNothing);
    await tapAndSettle(tester, button('Used up'));
    final ops = await queued(tester);
    expect(ops.single.type, 'item.consume');
    expect(ops.single.data, {'item_id': id(21), 'count': 1});
  });

  testSheet('a sync that leaves 2 packages lowers the counter to 2', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    final more = find.byKey(const ValueKey('count-more'));
    await tester.tap(more);
    await tester.pump();
    await tester.tap(more);
    await tester.pump();
    expect(counterValue(tester), '3');

    await tester.runAsync(
      () => store.replaceServerState(
        home,
        state(yogurts: [item(20, 10, '2026-12-09', count: 2)]),
        2,
      ),
    );
    await settle(tester);

    expect(counterValue(tester), '2');
    expect(
      tester
          .widget<ComeloRaisedButton>(find.byKey(const ValueKey('count-more')))
          .onPressed,
      isNull,
    );
    expect(find.text('of 2'), findsOneWidget);
  });

  testSheet('a sync that takes the row away closes the sheet', (tester) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    expect(find.byType(ItemSheet), findsOneWidget);

    await tester.runAsync(
      () => store.replaceServerState(home, state(yogurts: []), 2),
    );
    await settle(tester);

    expect(find.byType(ItemSheet), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testSheet('a sync that takes the row away closes the move sheet', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, onShelf('Yogurt'));
    await tapAndSettle(tester, button('Move'));
    expect(find.byType(MoveSheet), findsOneWidget);

    await tester.runAsync(
      () => store.replaceServerState(home, state(yogurts: []), 2),
    );
    await settle(tester);

    expect(find.byType(MoveSheet), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testSheet('Edit hands the row to the hook given', (tester) async {
    final edited = <PantryItem>[];
    await start(
      tester,
      home_: Consumer(
        builder: (context, ref, _) {
          final shown = ref.watch(shownStateProvider(home)).valueOrNull;
          return Scaffold(
            body: shown == null
                ? const SizedBox()
                : Center(
                    child: TextButton(
                      onPressed: () => showItemSheet(
                        context,
                        pantryView(
                          shown,
                        ).items.firstWhere((i) => i.name == 'Butter'),
                        onEdit: (context, row) => edited.add(row),
                      ),
                      child: const Text('open'),
                    ),
                  ),
          );
        },
      ),
    );
    await tapAndSettle(tester, find.text('open'));
    await tapAndSettle(tester, button('Edit'));

    expect(edited.single.id, id(23));
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final name in ['Yogurt', 'Milk']) {
      testSheet('no overflow at text 2.0 in ${locale.languageCode}: '
          '$name sheet and its move sheet', (tester) async {
        await start(
          tester,
          locale: locale,
          scale: 2,
          size: const Size(360, 640),
        );
        await openFromPad(tester, name);
        expect(find.byType(ItemSheet), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.drag(find.byType(ItemSheet), const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final move = button(locale.languageCode == 'it' ? 'Sposta' : 'Move');
        await tapAndSettle(tester, move);
        expect(find.byType(MoveSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final evening in [false, true]) {
      for (final action in ['discard', 'delete']) {
        testSheet('the $action confirm sheet fits at text 2.0 in '
            '${locale.languageCode}, ${evening ? 'evening' : 'day'}', (
          tester,
        ) async {
          await start(
            tester,
            locale: locale,
            scale: 2,
            size: const Size(360, 640),
            evening: evening,
          );
          await openFromPad(tester, 'Yogurt');
          final it = locale.languageCode == 'it';
          if (action == 'discard') {
            await tapAndSettle(tester, button(it ? 'Buttato' : 'Thrown away'));
          } else {
            await tester.drag(find.byType(ItemSheet), const Offset(0, -2000));
            await tester.pumpAndSettle();
            await tapAndSettle(
              tester,
              find.text(
                it
                    ? 'Elimina (inserito per errore)'
                    : 'Delete (added by mistake)',
              ),
            );
          }
          expect(find.byType(ConfirmSheet), findsOneWidget);
          expect(
            find.text(
              action == 'discard'
                  ? (it
                        ? 'Buttare questo prodotto?'
                        : 'Throw this product away?')
                  : (it
                        ? 'Eliminare questo prodotto?'
                        : 'Delete this product?'),
            ),
            findsOneWidget,
          );
          if (action == 'delete' && it) {
            expect(
              find.text(
                "Elimina Yogurt solo se l'avevi inserito per errore. "
                'Non si può annullare.',
              ),
              findsOneWidget,
            );
          }

          expect(
            find.text(it ? 'Elimina' : 'Delete'),
            action == 'delete' ? findsOneWidget : findsNothing,
          );
          expect(tester.takeException(), isNull);

          await tester.drag(find.byType(ConfirmSheet), const Offset(0, -2000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(confirmButton, findsOneWidget);
        });
      }
    }
  }
  group('multipacks', () {
    SyncState multipacks() => state(
      moreProducts: [
        product(30, 'Yogurt 4 x 125 g', unitsPerPackage: 4),
        product(31, 'Beer 6 x 33 cl', unitsPerPackage: 6, shape: 'bottle'),
        product(32, 'Tuna', unitsPerPackage: 3, shape: 'can'),
        product(33, 'Biscuits', unitsPerPackage: 1, shape: 'box'),
      ],
      moreItems: [
        item(40, 30, '2026-12-27', count: 2),
        item(41, 30, '2026-12-27'),
        item(42, 31, '2026-12-28', count: 6, countsPieces: true),
        item(
          43,
          32,
          '2026-12-29',
          openedOn: '2026-12-05',
          openedShelfLifeDays: 3,
        ),
        item(44, 33, '2026-12-26'),
      ],
    );

    testSheet('split is offered only for a multipack product and a packages '
        'item', (tester) async {
      await start(tester, initial: multipacks());

      await openFromPad(tester, 'Yogurt 4 x 125 g');
      expect(inSheet(splitLink()), findsOneWidget);
      await tester.tapAt(const Offset(195, 20));
      await settle(tester);

      // Counting pieces already: nothing to split.
      await openFromPad(tester, 'Beer 6 x 33 cl');
      expect(find.byType(ItemSheet), findsOneWidget);
      expect(find.textContaining('Split into'), findsNothing);
      await tester.tapAt(const Offset(195, 20));
      await settle(tester);

      // Pieces per package of 1: not a multipack.
      await openFromPad(tester, 'Biscuits');
      expect(find.byType(ItemSheet), findsOneWidget);
      expect(find.textContaining('Split into'), findsNothing);
      await tester.tapAt(const Offset(195, 20));
      await settle(tester);

      // Not decided either.
      await openFromPad(tester, 'Butter');
      expect(find.byType(ItemSheet), findsOneWidget);
      expect(find.textContaining('Split into'), findsNothing);
    });

    testSheet('the split link is a comfortable touch target', (tester) async {
      await start(tester, initial: multipacks());

      await openFromPad(tester, 'Yogurt 4 x 125 g');
      expect(
        tester.getSize(inSheet(splitLink())).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
    });

    testSheet('split asks first, then queues one item.split per item', (
      tester,
    ) async {
      await start(tester, initial: multipacks());
      await openFromPad(tester, 'Yogurt 4 x 125 g');
      await tapAndSettle(tester, splitLink());

      expect(find.text('Split into jars?'), findsOneWidget);
      expect(
        find.text(
          'Each package of Yogurt 4 x 125 g becomes 4 jars. '
          'This cannot be undone.',
        ),
        findsOneWidget,
      );
      expect(await queued(tester), isEmpty);

      await tapAndSettle(tester, confirmButton);

      expect(find.byType(ItemSheet), findsNothing);
      final ops = await queued(tester);
      expect([for (final op in ops) op.type], ['item.split', 'item.split']);
      expect([for (final op in ops) op.data['item_id']], [id(40), id(41)]);
      expect([for (final op in ops) op.data['units_per_package']], [4, 4]);
      final fresh = {for (final op in ops) op.data['new_item_id']};
      expect(fresh, hasLength(2));
      expect(fresh, isNot(contains(id(40))));
    });

    testSheet('Cancel of the split asks nothing of the pantry', (tester) async {
      await start(tester, initial: multipacks());
      await openFromPad(tester, 'Yogurt 4 x 125 g');
      await tapAndSettle(tester, splitLink());
      await tapAndSettle(tester, button('Cancel'));

      expect(find.byType(ItemSheet), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('an opened package says what its split leaves', (tester) async {
      await start(tester, initial: multipacks());
      await openFromPad(tester, 'Tuna');
      await tapAndSettle(tester, splitLink());

      expect(
        find.text(
          'The open package of Tuna becomes 3 cans: 1 in use and 2 still '
          'closed.',
        ),
        findsOneWidget,
      );
    });

    testSheet('an item that counts pieces says jars', (tester) async {
      await start(
        tester,
        initial: state(
          moreProducts: [product(30, 'Yogurt 4 x 125 g', unitsPerPackage: 4)],
          moreItems: [item(40, 30, '2026-12-27', count: 8, countsPieces: true)],
        ),
      );
      expect(
        find.descendant(
          of: find.byType(NotePad),
          matching: find.textContaining('8 jars', findRichText: true),
        ),
        findsOneWidget,
      );
      await openFromPad(tester, 'Yogurt 4 x 125 g');

      expect(inSheet(find.text('Jars')), findsOneWidget);
      expect(inSheet(find.textContaining('·  8 jars')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('count-more')));
      await tester.pump();
      await tapAndSettle(tester, button('Thrown away'));
      expect(
        find.text('Throw away 2 jars of Yogurt 4 x 125 g.'),
        findsOneWidget,
      );
    });

    SyncState pieces() => state(
      moreProducts: [
        product(30, 'Pot yogurt', unitsPerPackage: 4, package: '4 x 125 g'),
        product(31, 'Pot skyr', unitsPerPackage: 2),
      ],
      moreItems: [
        item(40, 30, '2026-12-27', count: 8, countsPieces: true),
        item(
          41,
          31,
          '2026-12-27',
          openedOn: '2026-12-05',
          openedShelfLifeDays: 3,
          countsPieces: true,
        ),
      ],
    );

    testSheet(
      'a packs row of a multipack explains itself and links the split',
      (tester) async {
        await start(tester, initial: multipacks());
        await openFromPad(tester, 'Yogurt 4 x 125 g');

        expect(inSheet(find.text('Counts packs (of 4 jars)')), findsOneWidget);
        expect(inSheet(button('Split into jars')), findsNothing);
        expect(
          find.descendant(
            of: splitLink(),
            matching: find.text('Split into jars'),
          ),
          findsOneWidget,
        );

        await tapAndSettle(tester, splitLink());
        expect(find.text('Split into jars?'), findsOneWidget);
        await tapAndSettle(tester, confirmButton);
        final ops = await queued(tester);
        expect([for (final op in ops) op.type], ['item.split', 'item.split']);
      },
    );

    testSheet('a pieces row lists without the piece quantity', (tester) async {
      await start(tester, initial: pieces());
      expect(
        find.descendant(
          of: find.byType(NotePad),
          matching: find.textContaining('8 jars', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(NotePad),
          matching: find.textContaining('125 g', findRichText: true),
        ),
        findsNothing,
      );
      await openFromPad(tester, 'Pot yogurt');
      expect(inSheet(find.textContaining('8 jars of 125 g')), findsOneWidget);
    });

    testSheet('a row of pieces says its amount of Q at every count', (
      tester,
    ) async {
      await start(tester, initial: pieces());
      await openFromPad(tester, 'Pot yogurt');
      expect(inSheet(find.textContaining('8 jars of 125 g')), findsOneWidget);
      await tester.tapAt(const Offset(195, 20));
      await settle(tester);

      // An opened piece: 1 jar, no quantity known.
      await openFromPad(tester, 'Pot skyr');
      expect(inSheet(find.textContaining('1 jar')), findsOneWidget);
      expect(inSheet(find.textContaining('jars')), findsNothing);
    });

    testSheet('the sheets of a piece say product, not package', (tester) async {
      await start(tester, initial: pieces());
      await openFromPad(tester, 'Pot yogurt');
      await tapAndSettle(tester, button('Use some'));
      expect(
        find.text(
          'The product will be marked as open. How many days does it keep '
          'once opened?',
        ),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text('Cancel'));
      await tapAndSettle(tester, button('Move'));
      expect(
        find.text('Tapping a place moves the product and closes the sheet.'),
        findsOneWidget,
      );
    });

    testSheet('the split reads in Italian', (tester) async {
      await start(tester, locale: const Locale('it'), initial: multipacks());
      await openFromPad(tester, 'Yogurt 4 x 125 g');
      expect(
        inSheet(find.text('Conta le confezioni (da 4 vasetti)')),
        findsOneWidget,
      );
      expect(inSheet(find.text('Dividi in vasetti')), findsOneWidget);
      await tapAndSettle(tester, splitLink());

      expect(find.text('Dividere in vasetti?'), findsOneWidget);
      expect(
        find.text(
          'Ogni confezione di Yogurt 4 x 125 g diventa 4 vasetti. '
          'Non si può annullare.',
        ),
        findsOneWidget,
      );
    });
  });

  group('correcting the packs', () {
    Finder addPack() => find.byKey(const ValueKey('item-add-pack'));
    Finder removePack() => find.byKey(const ValueKey('item-remove-pack'));

    bool enabledButton(WidgetTester tester, Finder finder) =>
        tester.widget<ComeloRaisedButton>(finder).onPressed != null;

    SyncState jars({int count = 8, int? unitsPerPackage = 8}) => state(
      moreProducts: [
        product(30, 'Pot yogurt', unitsPerPackage: unitsPerPackage),
      ],
      moreItems: [item(40, 30, '2026-12-27', count: count, countsPieces: true)],
    );

    testSheet('the correction line shows the quantity and adds one pack of '
        'pieces', (tester) async {
      await start(tester, initial: jars());
      await openFromPad(tester, 'Pot yogurt');

      expect(inSheet(find.text('In pantry: 8 jars')), findsOneWidget);
      await tapAndSettle(tester, addPack());

      final ops = await queued(tester);
      expect(ops, hasLength(1));
      expect(ops.single.type, 'item.add');
      expect(ops.single.data['item_id'], id(40));
      expect(ops.single.data['count'], 8);
      // The sheet stays open and counts again.
      expect(find.byType(ItemSheet), findsOneWidget);
      expect(inSheet(find.text('In pantry: 16 jars')), findsOneWidget);
    });

    testSheet('removing one pack is disabled at one pack or less', (
      tester,
    ) async {
      await start(
        tester,
        initial: state(
          moreProducts: [
            product(30, 'Pot yogurt', unitsPerPackage: 8),
            product(31, 'Pot skyr', unitsPerPackage: 8),
          ],
          moreItems: [
            item(40, 30, '2026-12-27', count: 8, countsPieces: true),
            item(41, 31, '2026-12-28', count: 16, countsPieces: true),
          ],
        ),
      );
      await openFromPad(tester, 'Pot yogurt');
      expect(enabledButton(tester, removePack()), isFalse);
      await tester.tapAt(const Offset(195, 20));
      await settle(tester);

      await openFromPad(tester, 'Pot skyr');
      expect(enabledButton(tester, removePack()), isTrue);
      await tapAndSettle(tester, removePack());

      final ops = await queued(tester);
      expect(ops, hasLength(1));
      expect(ops.single.type, 'item.remove');
      expect(ops.single.data, {'item_id': id(41), 'count': 8});
      expect(find.byType(ItemSheet), findsOneWidget);
      expect(inSheet(find.text('In pantry: 8 jars')), findsOneWidget);
      expect(enabledButton(tester, removePack()), isFalse);
    });

    testSheet('a second quick tap cannot take the last pack', (tester) async {
      // Holds the shown state back, as when the new count reaches the sheet
      // a moment after the action is queued.
      Completer<void>? held;
      await start(
        tester,
        initial: jars(count: 16),
        overrides: [
          shownStateProvider.overrideWith(
            (ref, householdId) =>
                watchShownState(
                  ref.watch(pantryStoreProvider),
                  householdId,
                  clock: ref.watch(clockProvider),
                ).asyncMap((shown) async {
                  await held?.future;
                  return shown;
                }),
          ),
        ],
      );
      await openFromPad(tester, 'Pot yogurt');
      await tester.ensureVisible(removePack());
      await tester.pumpAndSettle();

      held = Completer<void>();
      await tester.tap(removePack());
      await tester.pump();
      expect(await queued(tester), hasLength(1));
      expect(inSheet(find.text('In pantry: 16 jars')), findsOneWidget);
      await tester.tap(removePack(), warnIfMissed: false);
      await tester.pump();
      held.complete();
      held = null;
      await settle(tester);

      final ops = await queued(tester);
      expect([for (final op in ops) op.type], ['item.remove']);
      expect(ops.single.data, {'item_id': id(40), 'count': 8});
      expect(inSheet(find.text('In pantry: 8 jars')), findsOneWidget);
      expect(enabledButton(tester, removePack()), isFalse);
    });

    testSheet('a pack item steps by one', (tester) async {
      await start(
        tester,
        initial: state(
          moreProducts: [product(30, 'Crackers', shape: 'box')],
          moreItems: [item(40, 30, '2026-12-27', count: 2)],
        ),
      );
      await openFromPad(tester, 'Crackers');
      expect(inSheet(find.text('In pantry: 2 packs')), findsOneWidget);

      await tapAndSettle(tester, addPack());
      expect(inSheet(find.text('In pantry: 3 packs')), findsOneWidget);
      await tapAndSettle(tester, removePack());
      expect(inSheet(find.text('In pantry: 2 packs')), findsOneWidget);

      final ops = await queued(tester);
      expect([for (final op in ops) op.type], ['item.add', 'item.remove']);
      expect([for (final op in ops) op.data['count']], [1, 1]);
    });

    testSheet('pieces without a pack size step by one', (tester) async {
      await start(tester, initial: jars(count: 3, unitsPerPackage: null));
      await openFromPad(tester, 'Pot yogurt');

      await tapAndSettle(tester, addPack());
      await tapAndSettle(tester, removePack());

      final ops = await queued(tester);
      expect([for (final op in ops) op.type], ['item.add', 'item.remove']);
      expect([for (final op in ops) op.data['count']], [1, 1]);
    });

    testSheet('pieces not a multiple of the pack', (tester) async {
      await start(tester, initial: jars(count: 5));
      await openFromPad(tester, 'Pot yogurt');

      expect(inSheet(find.text('In pantry: 5 jars')), findsOneWidget);
      expect(enabledButton(tester, removePack()), isFalse);
      await tapAndSettle(tester, addPack());

      final ops = await queued(tester);
      expect(ops.single.type, 'item.add');
      expect(ops.single.data['count'], 8);
      expect(inSheet(find.text('In pantry: 13 jars')), findsOneWidget);
    });

    testSheet('an opened item has no correction line', (tester) async {
      await start(tester);
      await openFromPad(tester, 'Milk');

      expect(find.byType(ItemSheet), findsOneWidget);
      expect(addPack(), findsNothing);
      expect(removePack(), findsNothing);
      expect(find.textContaining('In pantry:'), findsNothing);
    });

    testSheet('the buttons say what they do', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester, initial: jars(count: 16));
      await openFromPad(tester, 'Pot yogurt');

      expect(find.bySemanticsLabel('Add one pack'), findsOneWidget);
      expect(find.bySemanticsLabel('Remove one pack'), findsOneWidget);
      semantics.dispose();
    });

    testSheet('the correction line reads in Italian', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(
        tester,
        locale: const Locale('it'),
        initial: state(
          moreProducts: [
            product(30, 'Pot yogurt', unitsPerPackage: 8),
            product(31, 'Crackers', shape: 'box'),
          ],
          moreItems: [
            item(40, 30, '2026-12-27', count: 16, countsPieces: true),
            item(41, 31, '2026-12-28', count: 2),
          ],
        ),
      );
      await openFromPad(tester, 'Pot yogurt');
      expect(inSheet(find.text('In dispensa: 16 vasetti')), findsOneWidget);
      expect(find.bySemanticsLabel('Aggiungi una confezione'), findsOneWidget);
      expect(find.bySemanticsLabel('Togli una confezione'), findsOneWidget);
      await tester.tapAt(const Offset(195, 20));
      await settle(tester);

      await openFromPad(tester, 'Crackers');
      expect(inSheet(find.text('In dispensa: 2 confezioni')), findsOneWidget);
      semantics.dispose();
    });
  });
}
