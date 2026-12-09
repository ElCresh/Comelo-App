import 'dart:async';
import 'dart:io' show FileSystemException;

import 'package:comelo/account/session.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/pantry/actions.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/edit_item_sheet.dart';
import 'package:comelo/ui/screens/edit_product_sheet.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/note_field.dart';
import 'package:comelo/ui/widgets/note_pad.dart';
import 'package:comelo/ui/widgets/shape_picker.dart';
import 'package:comelo/ui/widgets/showcase_shelf.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

ProductRow product(int n, String name, {String? brand}) => ProductRow(
  id: id(n),
  barcode: null,
  name: name,
  brand: brand,
  packageDescription: null,
  shape: null,
  resolvedShape: 'jar',
  typicalShelfLifeDays: null,
  openedShelfLifeDays: null,
);

ItemRow item(
  int n,
  int productId,
  String expiry, {
  int count = 1,
  String? openedOn,
  int? openedShelfLifeDays,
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
);

/// Today is 7 December 2026 in Rome. The yogurt is a row of 3 packages
/// (items 20 and 21), the milk an opened package, the butter a single one.
SyncState state() => SyncState(
  places: [PlaceRow(id: fridge, name: 'Fridge', type: 'fridge', position: 0)],
  products: [
    product(10, 'Yogurt'),
    product(11, 'Milk'),
    product(12, 'Butter', brand: 'Alpine'),
  ],
  items: [
    item(20, 10, '2026-12-09', count: 2),
    item(21, 10, '2026-12-09'),
    item(22, 11, '2026-12-19', openedOn: '2026-12-05', openedShelfLifeDays: 3),
    item(23, 12, '2026-12-10'),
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

/// Pantry actions that fail for a reason other than a changed row, such as
/// a full disk.
class _FailingActions implements PantryActions {
  int calls = 0;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls++;
    return Future<List<String>>.error(const FileSystemException('disk full'));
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

  Future<void> start(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Locale device = const Locale('en', 'GB'),
    double scale = 1,
    Size size = const Size(390, 844),
    SyncState? initial,
    List<Override> overrides = const [],
  }) async {
    // The order of numeric dates follows the device, not the app language.
    tester.platformDispatcher.localeTestValue = device;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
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

  Finder button(String label) => find.widgetWithText(ComeloRaisedButton, label);

  /// A button of the product form, open over the pack form.
  Finder productButton(String label) => find.descendant(
    of: find.byType(EditProductSheet),
    matching: button(label),
  );

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(NoteField, label),
    matching: find.byType(TextField),
  );

  String fieldText(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.pumpAndSettle();
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  Future<void> editItem(
    WidgetTester tester,
    String name, {
    bool it = false,
  }) async {
    await tapAndSettle(tester, onShelf(name));
    await tapAndSettle(tester, button(it ? 'Modifica' : 'Edit'));
  }

  Finder productLink({bool it = false}) => find.text(
    it
        ? 'Modifica il prodotto (nome, marca, forma…)'
        : 'Edit the product (name, brand, shape…)',
  );

  Future<void> editProduct(WidgetTester tester, String name) async {
    await editItem(tester, name);
    await tapAndSettle(tester, productLink());
  }

  group('the pack', () {
    testSheet('a row of pieces edits "Dates", not "the pack"', (tester) async {
      await start(
        tester,
        initial: SyncState(
          places: [
            PlaceRow(id: fridge, name: 'Fridge', type: 'fridge', position: 0),
          ],
          products: [product(10, 'Yogurt')],
          items: [
            ItemRow(
              id: id(20),
              productId: id(10),
              placeId: fridge,
              count: 4,
              expiryDate: '2026-12-09',
              expiryMonthOnly: false,
              openedOn: null,
              openedShelfLifeDays: null,
              closed: false,
              createdAt: '2026-12-01T08:00:00Z',
              countsPieces: true,
            ),
          ],
        ),
      );
      await editItem(tester, 'Yogurt');

      expect(find.text('Dates'), findsOneWidget);
      expect(find.text('Edit the pack'), findsNothing);
      expect(button('Save the dates'), findsOneWidget);
    });

    testSheet('Edit on the item sheet opens the pack form', (tester) async {
      await start(tester);
      await editItem(tester, 'Butter');

      expect(find.byType(ItemSheet), findsNothing);
      expect(find.byType(EditItemSheet), findsOneWidget);
      expect(find.text('Edit the pack'), findsOneWidget);
      expect(find.text('Butter  ·  Fridge'), findsOneWidget);
      expect(fieldText(tester, 'Day'), '10/12/2026');
    });

    testSheet('changing only the expiry sends only the expiry', (tester) async {
      await start(tester);
      await editItem(tester, 'Butter');
      await tapAndSettle(tester, find.text('Month only'));
      await type(tester, 'Month and year', '01/2027');
      await tapAndSettle(tester, button('Save'));

      expect(find.byType(EditItemSheet), findsNothing);
      final ops = await queued(tester);
      expect(ops.single.type, 'item.update');
      expect(ops.single.data, {
        'item_id': id(23),
        'expiry_date': '2027-01-01',
        'expiry_month_only': true,
      });
    });

    testSheet('a row of more items: one update per item', (tester) async {
      await start(tester);
      await editItem(tester, 'Yogurt');
      await tapAndSettle(tester, find.text('None'));
      await tapAndSettle(tester, button('Save'));

      final ops = await queued(tester);
      expect(
        [for (final op in ops) op.data],
        [
          {'item_id': id(20), 'expiry_date': null, 'expiry_month_only': false},
          {'item_id': id(21), 'expiry_date': null, 'expiry_month_only': false},
        ],
      );
    });

    testSheet('a date that does not exist is not saved', (tester) async {
      await start(tester);
      await editItem(tester, 'Butter');
      await type(tester, 'Day', '31/02/2027');
      await tapAndSettle(tester, button('Save'));

      expect(find.byType(EditItemSheet), findsOneWidget);
      expect(find.text('There is no such date.'), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('saving with no change queues nothing', (tester) async {
      await start(tester);
      await editItem(tester, 'Butter');
      await tapAndSettle(tester, button('Save'));

      expect(find.byType(EditItemSheet), findsNothing);
      expect(await queued(tester), isEmpty);
    });

    testSheet('Cancel closes the form and queues nothing', (tester) async {
      await start(tester);
      await editItem(tester, 'Butter');
      await type(tester, 'Day', '11/12/2026');
      await tapAndSettle(tester, button('Cancel'));

      expect(find.byType(EditItemSheet), findsNothing);
      expect(await queued(tester), isEmpty);
    });

    testSheet('the opening shows only for an opened package', (tester) async {
      await start(tester);
      await editItem(tester, 'Butter');
      expect(find.text('Opened package'), findsNothing);
      expect(field('Opened on'), findsNothing);
      await tapAndSettle(tester, button('Cancel'));

      await editItem(tester, 'Milk');
      expect(find.text('Milk  ·  Fridge  ·  opened'), findsOneWidget);
      expect(find.text('Opened package'), findsOneWidget);
      expect(fieldText(tester, 'Opened on'), '05/12/2026');
      expect(fieldText(tester, 'Keeps opened (days)'), '3');
      expect(
        find.text('Once opened it expires on 8 December 2026'),
        findsOneWidget,
      );
    });

    testSheet('changing the days once opened sends only them', (tester) async {
      await start(tester);
      await editItem(tester, 'Milk');
      await type(tester, 'Keeps opened (days)', '5');
      expect(
        find.text('Once opened it expires on 10 December 2026'),
        findsOneWidget,
      );
      await tapAndSettle(tester, button('Save'));

      final ops = await queued(tester);
      expect(ops.single.data, {'item_id': id(22), 'opened_shelf_life_days': 5});
    });

    testSheet('0 days once opened is refused on the field', (tester) async {
      await start(tester);
      await editItem(tester, 'Milk');
      await type(tester, 'Keeps opened (days)', '0');
      await tapAndSettle(tester, button('Save'));

      expect(find.text('From 1 to 3650 days.'), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('days once opened over 3650 are refused, without crashing', (
      tester,
    ) async {
      await start(tester);
      await editItem(tester, 'Milk');
      await type(tester, 'Keeps opened (days)', '999999999');
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Once opened it expires'), findsNothing);
      await tapAndSettle(tester, button('Save'));
      expect(find.text('From 1 to 3650 days.'), findsOneWidget);

      await type(tester, 'Keeps opened (days)', '3651');
      await tapAndSettle(tester, button('Save'));
      expect(find.text('From 1 to 3650 days.'), findsOneWidget);

      await type(tester, 'Keeps opened (days)', 'abc');
      await tapAndSettle(tester, button('Save'));
      expect(find.text('From 1 to 3650 days.'), findsOneWidget);
      expect(await queued(tester), isEmpty);

      await type(tester, 'Keeps opened (days)', '3650');
      expect(
        find.text('Once opened it expires on 2 December 2036'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testSheet('a server value of days out of range does not crash', (
      tester,
    ) async {
      // Written by another client that does not bound the days.
      final initial = state();
      final items = [
        for (final i in initial.items)
          i.id == id(22)
              ? ItemRow(
                  id: i.id,
                  productId: i.productId,
                  placeId: i.placeId,
                  count: i.count,
                  expiryDate: i.expiryDate,
                  expiryMonthOnly: i.expiryMonthOnly,
                  openedOn: i.openedOn,
                  openedShelfLifeDays: 999999999,
                  closed: i.closed,
                  createdAt: i.createdAt,
                )
              : i,
      ];
      await start(
        tester,
        initial: SyncState(
          places: initial.places,
          products: initial.products,
          items: items,
        ),
      );
      expect(tester.takeException(), isNull);
      final milk = find.descendant(
        of: find.byType(NotePad),
        matching: find.text('Milk'),
      );
      expect(milk, findsOneWidget);

      await tapAndSettle(tester, milk);
      expect(find.byType(ItemSheet), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapAndSettle(tester, button('Edit'));
      expect(find.byType(EditItemSheet), findsOneWidget);
      expect(fieldText(tester, 'Keeps opened (days)'), '999999999');
      expect(tester.takeException(), isNull);
      await tapAndSettle(tester, button('Save'));
      expect(find.text('From 1 to 3650 days.'), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('a new opening day is sent alone', (tester) async {
      await start(tester);
      await editItem(tester, 'Milk');
      await type(tester, 'Opened on', '06/12/2026');
      await tapAndSettle(tester, button('Save'));

      final ops = await queued(tester);
      expect(ops.single.data, {'item_id': id(22), 'opened_on': '2026-12-06'});
    });

    testSheet('on a US device the dates of the pack are month first', (
      tester,
    ) async {
      await start(tester, device: const Locale('en', 'US'));
      await editItem(tester, 'Milk');
      expect(fieldText(tester, 'Day'), '12/19/2026');
      expect(fieldText(tester, 'Opened on'), '12/5/2026');

      await type(tester, 'Opened on', '');
      await tapAndSettle(tester, button('Save'));
      expect(find.text('Write the date as MM/DD/YYYY.'), findsOneWidget);

      await type(tester, 'Opened on', '12/6/2026');
      await tapAndSettle(tester, button('Save'));
      final ops = await queued(tester);
      expect(ops.single.data, {'item_id': id(22), 'opened_on': '2026-12-06'});
    });
  });

  group('written dates follow the device', () {
    for (final (device, app, expected) in const [
      (Locale('en', 'GB'), Locale('en'), '8 December 2026'),
      (Locale('en', 'US'), Locale('en'), 'December 8, 2026'),
      (Locale('it', 'IT'), Locale('it'), '8 dicembre 2026'),
    ]) {
      testSheet('$device: the expiry once opened reads $expected', (
        tester,
      ) async {
        await start(tester, locale: app, device: device);
        await editItem(tester, 'Milk', it: app.languageCode == 'it');
        expect(find.textContaining(expected), findsOneWidget);
      });
    }
  });

  group('the product', () {
    testSheet('the link opens the product form over the pack form', (
      tester,
    ) async {
      await start(tester);
      await editProduct(tester, 'Butter');

      expect(find.byType(EditProductSheet), findsOneWidget);
      expect(find.text('Edit the product'), findsOneWidget);
      expect(find.text('Applies to every pack of Butter'), findsOneWidget);
      expect(fieldText(tester, 'Name'), 'Butter');
      expect(fieldText(tester, 'Brand'), 'Alpine');

      await tapAndSettle(tester, productButton('Cancel'));
      expect(find.byType(EditProductSheet), findsNothing);
      expect(find.byType(EditItemSheet), findsOneWidget);
    });

    testSheet('an empty name is refused on the field', (tester) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      await type(tester, 'Name', '  ');
      await tapAndSettle(tester, productButton('Save'));

      expect(find.byType(EditProductSheet), findsOneWidget);
      expect(find.text('Enter a name.'), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('a name over 150 characters is refused, 150 is not', (
      tester,
    ) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      await type(tester, 'Name', 'b' * 151);
      await tapAndSettle(tester, productButton('Save'));

      expect(find.text('Too long.'), findsOneWidget);
      expect(await queued(tester), isEmpty);

      await type(tester, 'Name', 'b' * 150);
      await tapAndSettle(tester, productButton('Save'));

      expect(find.byType(EditProductSheet), findsNothing);
      final ops = await queued(tester);
      expect(ops.single.data, {'product_id': id(12), 'name': 'b' * 150});
    });

    testSheet('changing the shape sends only the shape', (tester) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      await tapAndSettle(tester, find.byKey(const ValueKey('shape-bottle')));
      await tapAndSettle(tester, productButton('Save'));

      final ops = await queued(tester);
      expect(ops.single.type, 'product.update');
      expect(ops.single.data, {'product_id': id(12), 'shape': 'bottle'});
    });

    testSheet('the other fields are sent as typed, cleared when emptied', (
      tester,
    ) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      await type(tester, 'Brand', '');
      await type(tester, 'Package', '250 g');
      await type(tester, 'Barcode', '5701234567899');
      await type(tester, 'Keeps closed (days)', '30');
      await type(tester, 'Keeps opened (days)', '7');
      await tapAndSettle(tester, productButton('Save'));

      final ops = await queued(tester);
      expect(ops.single.data, {
        'product_id': id(12),
        'barcode': '5701234567899',
        'brand': null,
        'package_description': '250 g',
        'typical_shelf_life_days': 30,
        'opened_shelf_life_days': 7,
      });
    });

    /// A state with only the butter, as [units] pieces per package of the
    /// given shape.
    SyncState butter({int? units, String shape = 'jar'}) => SyncState(
      places: [
        PlaceRow(id: fridge, name: 'Fridge', type: 'fridge', position: 0),
      ],
      products: [
        ProductRow(
          id: id(12),
          barcode: null,
          name: 'Butter',
          brand: 'Alpine',
          packageDescription: null,
          shape: null,
          resolvedShape: shape,
          typicalShelfLifeDays: null,
          openedShelfLifeDays: null,
          unitsPerPackage: units,
        ),
      ],
      items: [item(23, 12, '2026-12-10')],
    );

    String counterValue(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const ValueKey('units-value'))).data!;

    testSheet('the product sheet changes pieces per pack with a counter', (
      tester,
    ) async {
      await start(tester, initial: butter(units: 4));
      await editProduct(tester, 'Butter');
      expect(find.text('Jars per pack'), findsOneWidget);
      expect(counterValue(tester), '4');
      expect(
        find.text(
          'Applies to what you add or split from now on; what is already in '
          'the pantry stays as it is.',
        ),
        findsOneWidget,
      );

      await tapAndSettle(tester, find.byKey(const ValueKey('units-more')));
      expect(counterValue(tester), '5');
      await tapAndSettle(tester, productButton('Save'));
      expect(find.byType(EditProductSheet), findsNothing);
      final ops = await queued(tester);
      expect(ops.single.type, 'product.update');
      expect(ops.single.data, {'product_id': id(12), 'units_per_package': 5});
    });

    testSheet('an untouched counter sends no pieces', (tester) async {
      await start(tester, initial: butter());
      await editProduct(tester, 'Butter');
      expect(counterValue(tester), '1');
      await type(tester, 'Name', 'Salted butter');
      await tapAndSettle(tester, productButton('Save'));
      expect((await queued(tester)).single.data, {
        'product_id': id(12),
        'name': 'Salted butter',
      });
    });

    testSheet('a counter put back to the value it had sends no pieces', (
      tester,
    ) async {
      await start(tester, initial: butter(units: 4));
      await editProduct(tester, 'Butter');
      await tapAndSettle(tester, find.byKey(const ValueKey('units-more')));
      await tapAndSettle(tester, find.byKey(const ValueKey('units-less')));
      await tapAndSettle(tester, productButton('Save'));
      expect(await queued(tester), isEmpty);
    });

    testSheet('1 is a value of its own for a product that had none', (
      tester,
    ) async {
      await start(tester, initial: butter());
      await editProduct(tester, 'Butter');
      await tapAndSettle(tester, find.byKey(const ValueKey('units-more')));
      await tapAndSettle(tester, find.byKey(const ValueKey('units-less')));
      await tapAndSettle(tester, productButton('Save'));
      // Touched, and 1 differs from "not decided": it is sent.
      expect((await queued(tester)).single.data, {
        'product_id': id(12),
        'units_per_package': 1,
      });
    });

    testSheet('the counter stops at 99', (tester) async {
      await start(tester, initial: butter(units: 99));
      await editProduct(tester, 'Butter');
      await tapAndSettle(tester, find.byKey(const ValueKey('units-more')));
      expect(counterValue(tester), '99');
    });

    testSheet('the piece name follows the shape picked in the sheet', (
      tester,
    ) async {
      await start(tester, initial: butter(units: 2, shape: 'box'));
      await editProduct(tester, 'Butter');
      expect(find.text('Pieces per pack'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const ValueKey('shape-bottle')));
      expect(find.text('Bottles per pack'), findsOneWidget);
    });

    testSheet('the counter is "Vasetti per confezione" in Italian', (
      tester,
    ) async {
      await start(
        tester,
        locale: const Locale('it'),
        initial: butter(units: 4),
      );
      await editItem(tester, 'Butter', it: true);
      await tapAndSettle(tester, productLink(it: true));
      expect(find.text('Vasetti per confezione'), findsOneWidget);
    });

    testSheet('days over 3650 are refused on both fields', (tester) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      await type(tester, 'Keeps closed (days)', '3651');
      await type(tester, 'Keeps opened (days)', '999999999');
      await tapAndSettle(tester, productButton('Save'));

      expect(find.text('From 1 to 3650 days.'), findsNWidgets(2));
      expect(find.byType(EditProductSheet), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('a store barcode is refused on the field', (tester) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      await type(tester, 'Barcode', '2001234567894');
      await tapAndSettle(tester, productButton('Save'));

      expect(
        find.text('This is a store code: it does not identify a product.'),
        findsOneWidget,
      );
      expect(find.byType(EditProductSheet), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('a barcode of the wrong length is refused on the field', (
      tester,
    ) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      await type(tester, 'Barcode', '12345');
      await tapAndSettle(tester, productButton('Save'));

      expect(find.text('A barcode has 8, 12 or 13 digits.'), findsOneWidget);
      expect(await queued(tester), isEmpty);
    });

    testSheet('the shape picker shows the nine shapes, the resolved marked', (
      tester,
    ) async {
      await start(tester);
      await editProduct(tester, 'Butter');

      final picker = find.byType(ShapePicker);
      expect(
        find.descendant(of: picker, matching: find.byType(SvgPicture)),
        findsNWidgets(9),
      );
      for (final name in [
        'Jar',
        'Bottle',
        'Can',
        'Box',
        'Carton',
        'Bag',
        'Tray',
        'Eggs',
        'Generic',
      ]) {
        expect(
          find.descendant(of: picker, matching: find.text(name)),
          findsOneWidget,
        );
      }
      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.byKey(const ValueKey('shape-jar'))),
        isSemantics(isSelected: true),
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('shape-bottle'))),
        isSemantics(isSelected: false),
      );
      handle.dispose();
    });
  });

  group('when an action fails', () {
    bool enabled(WidgetTester tester, Finder finder) =>
        tester.widget<ComeloRaisedButton>(finder).onPressed != null;

    testSheet('a failure other than a changed row leaves the sheets usable', (
      tester,
    ) async {
      final failing = _FailingActions();
      await start(
        tester,
        overrides: [pantryActionsProvider.overrideWithValue(failing)],
      );
      await tapAndSettle(tester, onShelf('Butter'));
      await tapAndSettle(tester, button('Used up'));
      expect(failing.calls, 1);
      expect(tester.takeException(), isNull);
      expect(find.byType(ItemSheet), findsOneWidget);
      expect(enabled(tester, button('Used up')), isTrue);

      await tapAndSettle(tester, button('Edit'));
      await type(tester, 'Day', '11/12/2026');
      await tapAndSettle(tester, button('Save'));
      expect(failing.calls, 2);
      expect(tester.takeException(), isNull);
      expect(find.byType(EditItemSheet), findsOneWidget);
      expect(enabled(tester, button('Save')), isTrue);

      await tapAndSettle(tester, productLink());
      await type(tester, 'Brand', 'Other');
      await tapAndSettle(tester, productButton('Save'));
      expect(failing.calls, 3);
      expect(tester.takeException(), isNull);
      expect(find.byType(EditProductSheet), findsOneWidget);
      expect(enabled(tester, productButton('Save')), isTrue);
    });

    testSheet('removing the active household closes the open sheets', (
      tester,
    ) async {
      await start(tester);
      await editProduct(tester, 'Butter');
      expect(find.byType(EditProductSheet), findsOneWidget);
      expect(find.byType(EditItemSheet), findsOneWidget);

      await tester.runAsync(() => store.replaceHouseholds(const []));
      await settle(tester);

      expect(find.byType(EditProductSheet), findsNothing);
      expect(find.byType(EditItemSheet), findsNothing);
      expect(find.byType(ItemSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testSheet('removing the active household closes the item sheet', (
      tester,
    ) async {
      await start(tester);
      await tapAndSettle(tester, onShelf('Butter'));
      expect(find.byType(ItemSheet), findsOneWidget);

      await tester.runAsync(() => store.replaceHouseholds(const []));
      await settle(tester);

      expect(find.byType(ItemSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('with the keyboard up', () {
    const keyboard = 350.0;
    const height = 844.0;

    /// Raises a fake keyboard of [keyboard] pixels while [label] has focus.
    Future<void> raiseKeyboard(WidgetTester tester, Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
    }

    void expectAboveKeyboard(WidgetTester tester, Finder finder) {
      final rect = tester.getRect(finder);
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(height - keyboard));
    }

    for (final scale in const [1.0, 2.0]) {
      testSheet('the pack form stays above the keyboard at text $scale', (
        tester,
      ) async {
        await start(tester, scale: scale);
        await editItem(tester, 'Milk');
        final days = field('Keeps opened (days)');
        await raiseKeyboard(tester, days);

        expect(tester.testTextInput.isVisible, isTrue);
        expectAboveKeyboard(tester, days);
        await tester.ensureVisible(button('Save'));
        await tester.pumpAndSettle();
        expectAboveKeyboard(tester, button('Save'));
        expect(tester.takeException(), isNull);
      });

      testSheet('the product form stays above the keyboard at text $scale', (
        tester,
      ) async {
        await start(tester, scale: scale);
        await editProduct(tester, 'Butter');
        final days = find.descendant(
          of: find.byType(EditProductSheet),
          matching: field('Keeps opened (days)'),
        );
        await raiseKeyboard(tester, days);

        expectAboveKeyboard(tester, days);
        await tester.ensureVisible(productButton('Save'));
        await tester.pumpAndSettle();
        expectAboveKeyboard(tester, productButton('Save'));
        expect(tester.takeException(), isNull);
      });
    }
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    testSheet('no overflow at text 2.0 in ${locale.languageCode}: '
        'the pack and product forms', (tester) async {
      await start(tester, locale: locale, scale: 2, size: const Size(360, 640));
      final it = locale.languageCode == 'it';
      await editItem(tester, 'Milk', it: it);
      expect(find.byType(EditItemSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(EditItemSheet), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tapAndSettle(tester, productLink(it: it));
      expect(find.byType(EditProductSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(EditProductSheet), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
