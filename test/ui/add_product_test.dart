import 'package:comelo/api/api_error.dart';
import 'package:comelo/api/product_lookup_api.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/data/shown_state.dart';
import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_api.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/add/add_item_form.dart';
import 'package:comelo/ui/screens/add/add_product_screen.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/note_field.dart';
import 'package:comelo/ui/widgets/note_pad.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../support/fake_lookup.dart';
import '../support/pantry_app.dart';
import '../sync/engine/fake_server.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const home = pantryHome;
const greekBarcode = '5201054017036';
const newBarcode = '4006381333931';

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

ProductRow product(
  int n,
  String name, {
  String? brand,
  String? package,
  String? barcode,
  String shape = 'jar',
  int? unitsPerPackage,
}) => ProductRow(
  id: id(n),
  barcode: barcode,
  name: name,
  brand: brand,
  packageDescription: package,
  shape: null,
  resolvedShape: shape,
  typicalShelfLifeDays: null,
  openedShelfLifeDays: null,
  unitsPerPackage: unitsPerPackage,
);

ItemRow item(
  int n,
  int productId,
  int placeId,
  String createdAt, {
  String expiry = '2026-12-20',
  int count = 1,
}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: id(placeId),
  count: count,
  expiryDate: expiry,
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: false,
  createdAt: createdAt,
);

final places = [
  PlaceRow(id: id(1), name: 'Fridge', type: 'fridge', position: 0),
  PlaceRow(id: id(2), name: 'Freezer', type: 'freezer', position: 1),
  PlaceRow(id: id(3), name: 'Pantry', type: 'pantry', position: 2),
];

/// Greek yogurt (10) was last put in the freezer; the drinking yogurt (11)
/// never had a package; the coffee (12) is in the pantry.
SyncState state() => SyncState(
  places: places,
  products: [
    product(
      10,
      'Greek yogurt',
      brand: 'Fage',
      package: '170 g',
      barcode: greekBarcode,
    ),
    product(11, 'Drinking yogurt', brand: 'Yomo', shape: 'carton'),
    product(12, 'Coffee', brand: 'Lavazza', shape: 'bag'),
  ],
  items: [
    item(20, 10, 2, '2026-12-05T08:00:00Z'),
    item(21, 12, 3, '2026-12-01T08:00:00Z'),
  ],
);

const offProposals = [
  ProductProposal(
    barcode: '5200000000001',
    name: 'Greek yogurt 0%',
    brand: 'Fage',
    quantity: '500 g',
  ),
  ProductProposal(
    barcode: greekBarcode,
    name: 'Greek yogurt (same code)',
    brand: 'Fage',
  ),
  ProductProposal(barcode: '5200000000002', name: 'Yogurt with honey'),
];

/// A sync server that can be cut off.
class SwitchableServer implements SyncApi {
  SwitchableServer(this.server);

  final FakeSyncServer server;
  bool online = false;

  @override
  Future<({SyncState state, int cursor})> snapshot(String householdId) {
    if (!online) throw const NetworkFailure();
    return server.snapshot(householdId);
  }

  @override
  Future<
    ({List<OperationOutcome> results, SyncChangesData changes, int cursor})
  >
  sync(String householdId, int cursor, List<PendingOperation> operations) {
    if (!online) throw const NetworkFailure();
    return server.sync(householdId, cursor, operations);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);

  late PantryApp app;
  late FakeLookup lookup;

  Future<void> start(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Locale device = const Locale('en', 'GB'),
    double scale = 1,
    SyncState? initial,
    SyncEngine Function(PantryStore store)? engine,
  }) async {
    // The order of numeric dates follows the device, not the app language.
    tester.platformDispatcher.localeTestValue = device;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    app = PantryApp();
    lookup = FakeLookup();
    await app.start(
      tester,
      initial ?? state(),
      locale: locale,
      scale: scale,
      engine: engine,
      overrides: [productLookupApiProvider.overrideWithValue(lookup)],
    );
  }

  void testAdd(String description, WidgetTesterCallback body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await app.stop(tester);
    });
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder onScreen(Finder finder) =>
      find.descendant(of: find.byType(AddProductScreen), matching: finder);

  Finder inForm(Finder finder) =>
      find.descendant(of: find.byType(AddItemForm), matching: finder);

  Finder button(String label) => find.widgetWithText(ComeloRaisedButton, label);

  Finder field(String label) => inForm(
    find.descendant(
      of: find.widgetWithText(NoteField, label),
      matching: find.byType(TextField),
    ),
  );

  Future<void> openAdd(WidgetTester tester) =>
      tapAndSettle(tester, find.byKey(const ValueKey('pad-add')));

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(onScreen(find.byType(TextField)), text);
    await settle(tester);
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.pumpAndSettle();
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  /// Fills the expiry day and adds.
  Future<void> addWithDay(WidgetTester tester, String day) async {
    await type(tester, 'Day', day);
    await tapAndSettle(tester, inForm(button('Add')));
  }

  testAdd('"+ Add" beside the pad search opens the add page', (tester) async {
    await start(tester);
    final add = find.byKey(const ValueKey('pad-add'));
    expect(
      find.descendant(of: find.byType(PadHeader), matching: add),
      findsOneWidget,
    );
    await openAdd(tester);

    expect(find.byType(AddProductScreen), findsOneWidget);
    expect(find.text('Add a product'), findsOneWidget);
    expect(find.text('Name or barcode'), findsOneWidget);
    // With nothing typed: every product, the most recently used first.
    expect(find.text('ALREADY AT HOME'), findsOneWidget);
    final ys = [
      for (final name in ['Greek yogurt', 'Coffee', 'Drinking yogurt'])
        tester.getTopLeft(onScreen(find.text(name))).dy,
    ];
    expect(ys, orderedEquals([...ys]..sort()));
  });

  testAdd('the catalogue is searched at every key, with no request', (
    tester,
  ) async {
    await start(tester);
    await openAdd(tester);
    await search(tester, 'yog');

    expect(onScreen(find.text('Greek yogurt')), findsOneWidget);
    expect(onScreen(find.text('Drinking yogurt')), findsOneWidget);
    expect(onScreen(find.text('Coffee')), findsNothing);
    expect(onScreen(find.text('Fage · 170 g')), findsOneWidget);

    await search(tester, 'lavazza');
    expect(onScreen(find.text('Coffee')), findsOneWidget);
    expect(onScreen(find.text('Greek yogurt')), findsNothing);
    expect(lookup.barcodeCalls, isEmpty);
    expect(lookup.nameCalls, isEmpty);
  });

  group('barcode', () {
    testAdd('a valid code not in the catalogue is looked up and proposed', (
      tester,
    ) async {
      await start(tester);
      lookup.barcodes = {
        newBarcode: const BarcodeResult(
          barcode: newBarcode,
          found: true,
          name: 'Skyr',
          brand: 'Arla',
          quantity: '450 g',
        ),
      };
      await openAdd(tester);
      await search(tester, newBarcode);

      expect(lookup.barcodeCalls, [newBarcode]);
      expect(lookup.nameCalls, isEmpty);
      expect(onScreen(find.text('Skyr')), findsOneWidget);
      expect(onScreen(find.text('Arla · 450 g')), findsOneWidget);
      expect(find.text('DATA FROM OPEN FOOD FACTS (ODBL)'), findsOneWidget);
    });

    testAdd('a code of the catalogue finds the product and is not looked up', (
      tester,
    ) async {
      await start(tester);
      await openAdd(tester);
      await search(tester, greekBarcode);

      expect(onScreen(find.text('Greek yogurt')), findsOneWidget);
      expect(lookup.barcodeCalls, isEmpty);
    });

    testAdd('an in-store code is not looked up', (tester) async {
      await start(tester);
      await openAdd(tester);
      await search(tester, '2012345000017');

      expect(lookup.barcodeCalls, isEmpty);
      expect(
        find.text('This is a store code: it does not identify a product.'),
        findsOneWidget,
      );
    });

    testAdd('a store-brand EAN-8 code is looked up, not called a store code', (
      tester,
    ) async {
      await start(tester);
      await openAdd(tester);
      await search(tester, '20158408');

      expect(lookup.barcodeCalls, ['0000020158408']);
      expect(
        find.text('This is a store code: it does not identify a product.'),
        findsNothing,
      );
    });

    testAdd('a code Open Food Facts does not know is said in a line', (
      tester,
    ) async {
      await start(tester);
      await openAdd(tester);
      await search(tester, newBarcode);

      expect(
        find.text('Open Food Facts does not know this barcode.'),
        findsOneWidget,
      );
    });

    testAdd('a scanned code is looked up at once', (tester) async {
      await start(tester);
      final context = tester.element(find.byType(NotePad));
      showAddProduct(context, scannedCode: newBarcode);
      await settle(tester);

      expect(lookup.barcodeCalls, [newBarcode]);
      expect(
        tester
            .widget<TextField>(onScreen(find.byType(TextField)))
            .controller!
            .text,
        newBarcode,
      );
    });

    testAdd('unavailable leaves the catalogue with a line, no error', (
      tester,
    ) async {
      await start(tester);
      lookup.failure = const LookupUnavailable();
      await openAdd(tester);
      await search(tester, newBarcode);

      expect(lookup.barcodeCalls, [newBarcode]);
      expect(
        find.text('Open Food Facts cannot be reached right now'),
        findsOneWidget,
      );
      expect(button('+ New product by hand'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Open Food Facts by name', () {
    testAdd('is asked only on a tap, with 3 characters or more', (
      tester,
    ) async {
      await start(tester);
      lookup.proposals = offProposals;
      await openAdd(tester);
      await search(tester, 'yo');

      expect(button('Search Open Food Facts'), findsNothing);
      expect(
        find.text('Type at least 3 letters to search Open Food Facts too.'),
        findsOneWidget,
      );

      await search(tester, 'yog');
      expect(button('Search Open Food Facts'), findsOneWidget);
      expect(lookup.nameCalls, isEmpty);

      await tapAndSettle(tester, button('Search Open Food Facts'));
      expect(lookup.nameCalls, ['yog']);
      expect(button('Search Open Food Facts'), findsNothing);
      expect(find.text('DATA FROM OPEN FOOD FACTS (ODBL)'), findsOneWidget);
      expect(onScreen(find.text('Greek yogurt 0%')), findsOneWidget);
      expect(onScreen(find.text('Yogurt with honey')), findsOneWidget);
      // A proposal with a barcode of the catalogue is left out.
      expect(onScreen(find.text('Greek yogurt (same code)')), findsNothing);

      // The catalogue comes first.
      double y(String text) => tester.getTopLeft(onScreen(find.text(text))).dy;
      expect(y('ALREADY AT HOME'), lessThan(y('Greek yogurt')));
      expect(y('Drinking yogurt'), lessThan(y('Greek yogurt 0%')));
      expect(lookup.barcodeCalls, isEmpty);
    });

    testAdd('changing the text takes the results away', (tester) async {
      await start(tester);
      lookup.proposals = offProposals;
      await openAdd(tester);
      await search(tester, 'yog');
      await tapAndSettle(tester, button('Search Open Food Facts'));
      await search(tester, 'yogu');

      expect(onScreen(find.text('Greek yogurt 0%')), findsNothing);
      expect(button('Search Open Food Facts'), findsOneWidget);
      expect(lookup.nameCalls, ['yog']);
    });

    testAdd('unavailable leaves only the catalogue, with a line', (
      tester,
    ) async {
      await start(tester);
      lookup.failure = const LookupUnavailable();
      await openAdd(tester);
      await search(tester, 'yog');
      await tapAndSettle(tester, button('Search Open Food Facts'));

      expect(lookup.nameCalls, ['yog']);
      expect(
        find.text('Open Food Facts cannot be reached right now'),
        findsOneWidget,
      );
      expect(onScreen(find.text('Greek yogurt')), findsOneWidget);
      expect(find.text('DATA FROM OPEN FOOD FACTS (ODBL)'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testAdd('nothing found is said in a line', (tester) async {
      await start(tester);
      await openAdd(tester);
      await search(tester, 'zzz');
      await tapAndSettle(tester, button('Search Open Food Facts'));

      expect(find.text('Nothing found on Open Food Facts.'), findsOneWidget);
    });
  });

  group('the form', () {
    testAdd('a product of the catalogue queues only item.add', (tester) async {
      await start(tester);
      await openAdd(tester);
      await search(tester, 'greek');
      await tapAndSettle(tester, onScreen(find.text('Greek yogurt')));

      expect(find.byType(AddItemForm), findsOneWidget);
      expect(inForm(find.text('Fage  ·  170 g')), findsOneWidget);
      expect(find.text('Proposed: where you put it last time'), findsOneWidget);
      await tapAndSettle(
        tester,
        inForm(find.byKey(const ValueKey('count-more'))),
      );
      await addWithDay(tester, '21/12/2026');

      expect(find.byType(AddItemForm), findsNothing);
      expect(find.byType(AddProductScreen), findsNothing);
      final ops = await app.queued(tester);
      expect(ops.single.type, 'item.add');
      expect(ops.single.id, matches(_uuid));
      expect(ops.single.data, {
        'item_id': ops.single.data['item_id'],
        'product_id': id(10),
        'place_id': id(2),
        'count': 2,
        'expiry_date': '2026-12-21',
        'expiry_month_only': false,
      });
      expect(ops.single.data['item_id'], matches(_uuid));
      // Back on the pantry, the new packages show at once.
      expect(find.text('Greek yogurt  Fage'), findsWidgets);
    });

    /// The state with a yogurt pack (13) of [units] pieces per package.
    SyncState withMultipack({int units = 4}) {
      final base = state();
      return SyncState(
        places: base.places,
        products: [
          ...base.products,
          product(
            13,
            'Yogurt pack',
            package: '4 x 125 g',
            unitsPerPackage: units,
          ),
        ],
        items: base.items,
      );
    }

    Finder byKey(String key) => inForm(find.byKey(ValueKey(key)));

    String valueOf(WidgetTester tester, String key) =>
        tester.widget<Text>(byKey(key)).data!;

    testAdd('a 4-piece catalog product shows both counters and the total', (
      tester,
    ) async {
      await start(tester, initial: withMultipack());
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));

      expect(inForm(find.text('Packs')), findsOneWidget);
      expect(inForm(find.text('How many packs')), findsNothing);
      expect(inForm(find.text('Jars in each')), findsOneWidget);
      expect(valueOf(tester, 'units-value'), '4');
      expect(byKey('add-multipack'), findsNothing);
      // The pieces stop at 99 without saying so.
      expect(inForm(find.text('of 99')), findsNothing);
      expect(
        find.descendant(
          of: byKey('add-total'),
          matching: find.text('Adds 4 jars of 125 g'),
        ),
        findsOneWidget,
      );
      await tapAndSettle(tester, byKey('count-more'));
      expect(inForm(find.text('Adds 8 jars of 125 g')), findsOneWidget);
      await addWithDay(tester, '21/12/2026');

      // The pieces were not touched: the product is left as it is.
      final ops = await app.queued(tester);
      expect(ops.single.type, 'item.add');
      expect(ops.single.data, {
        'item_id': ops.single.data['item_id'],
        'product_id': id(13),
        'place_id': id(1),
        'count': 8,
        'expiry_date': '2026-12-21',
        'expiry_month_only': false,
        'counts_pieces': true,
      });
    });

    testAdd('changing the pieces of a catalog product updates it first', (
      tester,
    ) async {
      await start(tester, initial: withMultipack());
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));
      await tapAndSettle(tester, byKey('units-more'));
      await tapAndSettle(tester, byKey('units-more'));

      expect(valueOf(tester, 'units-value'), '6');
      expect(inForm(find.text('Adds 6 jars of 125 g')), findsOneWidget);
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.update', 'item.add']);
      expect(ops[0].data, {'product_id': id(13), 'units_per_package': 6});
      expect(ops[1].data['product_id'], id(13));
      expect(ops[1].data['count'], 6);
      expect(ops[1].data['counts_pieces'], isTrue);
    });

    testAdd('touching the pieces back to where they were updates nothing', (
      tester,
    ) async {
      await start(tester, initial: withMultipack());
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));
      await tapAndSettle(tester, byKey('units-more'));
      await tapAndSettle(tester, byKey('units-less'));
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect(ops.single.type, 'item.add');
      expect(ops.single.data['count'], 4);
    });

    testAdd('a plain product offers the multipack link', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Coffee')));

      expect(inForm(find.text('How many packs')), findsOneWidget);
      expect(inForm(find.text('Jars in each')), findsNothing);
      expect(inForm(find.text('Bags in each')), findsNothing);
      expect(inForm(find.text('Pieces in each')), findsNothing);
      expect(byKey('units-value'), findsNothing);
      expect(byKey('add-total'), findsNothing);
      expect(byKey('add-multipack'), findsOneWidget);
      expect(inForm(find.text('Is it a multipack?')), findsOneWidget);

      await tapAndSettle(tester, byKey('add-multipack'));
      expect(byKey('add-multipack'), findsNothing);
      expect(inForm(find.text('Packs')), findsOneWidget);
      expect(inForm(find.text('Pieces in each')), findsOneWidget);
      expect(valueOf(tester, 'units-value'), '1');
      expect(byKey('add-total'), findsNothing);
      await addWithDay(tester, '21/12/2026');

      // Opened by hand, 1 is a choice: the product is told it is not a
      // multipack, and packages are added.
      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.update', 'item.add']);
      expect(ops[0].data, {'product_id': id(12), 'units_per_package': 1});
      expect(ops[1].data['count'], 1);
      expect(ops[1].data.containsKey('counts_pieces'), isFalse);
    });

    testAdd('the multipack link is a comfortable touch target', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Coffee')));

      expect(
        tester.getSize(byKey('add-multipack')).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
    });

    testAdd('the link then 2 pieces adds pieces', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Coffee')));
      await tapAndSettle(tester, byKey('add-multipack'));
      await tapAndSettle(tester, byKey('units-more'));

      expect(
        find.descendant(
          of: byKey('add-total'),
          matching: find.text('Adds 2 pieces'),
        ),
        findsOneWidget,
      );
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.update', 'item.add']);
      expect(ops[0].data, {'product_id': id(12), 'units_per_package': 2});
      expect(ops[1].data['count'], 2);
      expect(ops[1].data['counts_pieces'], isTrue);
    });

    testAdd('a product without pieces adds plain packages', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Coffee')));
      await tapAndSettle(tester, inForm(find.text('None')));
      await tapAndSettle(tester, inForm(button('Add')));

      final op = (await app.queued(tester)).single;
      expect(op.type, 'item.add');
      expect(op.data['count'], 1);
      expect(op.data.containsKey('counts_pieces'), isFalse);
    });

    Future<void> findSixPack(WidgetTester tester) async {
      await start(tester);
      lookup.barcodes = {
        newBarcode: const BarcodeResult(
          barcode: newBarcode,
          found: true,
          name: 'Beer',
          brand: 'Moretti',
          quantity: '6 x 33 cl',
          shape: PackageShape.bottle,
        ),
      };
      await openAdd(tester);
      await search(tester, newBarcode);
      await tapAndSettle(tester, onScreen(find.text('Beer')));
    }

    testAdd('a new six-pack from Open Food Facts starts at 6', (tester) async {
      await findSixPack(tester);

      expect(inForm(find.text('Bottles in each')), findsOneWidget);
      expect(valueOf(tester, 'units-value'), '6');
      expect(inForm(find.text('Adds 6 bottles of 33 cl')), findsOneWidget);
      expect(byKey('add-multipack'), findsNothing);
      await tapAndSettle(tester, byKey('count-more'));
      expect(inForm(find.text('Adds 12 bottles of 33 cl')), findsOneWidget);
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.create', 'item.add']);
      expect(ops[0].data, {
        'product_id': ops[0].data['product_id'],
        'barcode': newBarcode,
        'name': 'Beer',
        'brand': 'Moretti',
        'package_description': '6 x 33 cl',
        'units_per_package': 6,
      });
      expect(ops[1].data['count'], 12);
      expect(ops[1].data['counts_pieces'], isTrue);
    });

    testAdd('taking a new six-pack down to 1 adds packs', (tester) async {
      await findSixPack(tester);
      for (var i = 0; i < 5; i++) {
        await tapAndSettle(tester, byKey('units-less'));
      }

      expect(valueOf(tester, 'units-value'), '1');
      expect(byKey('add-total'), findsNothing);
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.create', 'item.add']);
      expect(ops[0].data['units_per_package'], 1);
      expect(ops[1].data['count'], 1);
      expect(ops[1].data.containsKey('counts_pieces'), isFalse);
    });

    testAdd('a new product without a proposal sends no pieces', (tester) async {
      await start(tester);
      lookup.barcodes = {
        newBarcode: const BarcodeResult(
          barcode: newBarcode,
          found: true,
          name: 'Skyr',
          quantity: '450 g',
        ),
      };
      await openAdd(tester);
      await search(tester, newBarcode);
      await tapAndSettle(tester, onScreen(find.text('Skyr')));

      expect(byKey('add-multipack'), findsOneWidget);
      expect(byKey('units-value'), findsNothing);
      expect(inForm(find.text('How many packs')), findsOneWidget);
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.create', 'item.add']);
      expect(ops[0].data.containsKey('units_per_package'), isFalse);
      expect(ops[1].data['count'], 1);
      expect(ops[1].data.containsKey('counts_pieces'), isFalse);
    });

    testAdd('the pieces counter stops at 99', (tester) async {
      await start(tester, initial: withMultipack(units: 98));
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));
      await tapAndSettle(tester, byKey('units-more'));

      expect(valueOf(tester, 'units-value'), '99');
      expect(inForm(find.text('of 99')), findsNothing);
      expect(
        tester.widget<ComeloRaisedButton>(byKey('units-more')).onPressed,
        isNull,
      );
    });

    testAdd('the counters read in Italian', (tester) async {
      await start(tester, locale: const Locale('it'), initial: withMultipack());
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));

      expect(inForm(find.text('Confezioni')), findsOneWidget);
      expect(inForm(find.text('Vasetti in ognuna')), findsOneWidget);
      expect(inForm(find.text('Entrano 4 vasetti da 125 g')), findsOneWidget);
      await tapAndSettle(tester, inForm(button('Annulla')));

      await tapAndSettle(tester, onScreen(find.text('Coffee')));
      expect(inForm(find.text('Quante confezioni')), findsOneWidget);
      expect(inForm(find.text('È una confezione multipla?')), findsOneWidget);
      await tapAndSettle(tester, byKey('add-multipack'));
      expect(inForm(find.text('Pezzi in ognuna')), findsOneWidget);
    });

    testAdd('each counter names itself to screen readers', (tester) async {
      await start(tester, initial: withMultipack());
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));

      expect(find.bySemanticsLabel('One more: Jars in each'), findsOneWidget);
      expect(find.bySemanticsLabel('One less: Jars in each'), findsOneWidget);
      expect(find.bySemanticsLabel('One more: Packs'), findsOneWidget);
      expect(find.bySemanticsLabel('One less: Packs'), findsOneWidget);
      await tapAndSettle(tester, inForm(button('Cancel')));

      await app.stop(tester);
      await start(tester, locale: const Locale('it'), initial: withMultipack());
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));
      expect(
        find.bySemanticsLabel('Una in più: Vasetti in ognuna'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Una in meno: Confezioni'), findsOneWidget);
    });

    testAdd('a product with 1 piece per package keeps the link', (
      tester,
    ) async {
      final base = state();
      await start(
        tester,
        initial: SyncState(
          places: base.places,
          products: [
            ...base.products,
            product(14, 'Single jar', unitsPerPackage: 1),
          ],
          items: base.items,
        ),
      );
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Single jar')));

      expect(byKey('add-multipack'), findsOneWidget);
      expect(inForm(find.text('How many packs')), findsOneWidget);
      expect(byKey('units-value'), findsNothing);
      await addWithDay(tester, '21/12/2026');

      final op = (await app.queued(tester)).single;
      expect(op.type, 'item.add');
      expect(op.data['product_id'], id(14));
      expect(op.data['count'], 1);
      expect(op.data.containsKey('counts_pieces'), isFalse);
    });

    testAdd('large text keeps both counters usable', (tester) async {
      await start(tester, scale: 2, initial: withMultipack());
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Yogurt pack')));
      expect(tester.takeException(), isNull);

      await tapAndSettle(tester, byKey('units-more'));
      expect(tester.takeException(), isNull);
      expect(valueOf(tester, 'units-value'), '5');
      expect(inForm(find.text('Adds 5 jars of 125 g')), findsOneWidget);
    });

    testAdd('another place can be chosen', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Coffee')));
      await tapAndSettle(
        tester,
        inForm(find.byKey(ValueKey('add-place-${id(1)}'))),
      );
      await tapAndSettle(tester, inForm(find.text('None')));
      await tapAndSettle(tester, inForm(button('Add')));

      final op = (await app.queued(tester)).single;
      expect(op.data['place_id'], id(1));
      expect(op.data['expiry_date'], isNull);
    });

    testAdd('a product never put away goes to the first place', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Drinking yogurt')));

      expect(find.text('Proposed: where you put it last time'), findsNothing);
      await tapAndSettle(tester, inForm(find.text('None')));
      await tapAndSettle(tester, inForm(button('Add')));
      expect((await app.queued(tester)).single.data['place_id'], id(1));
    });

    testAdd('without an expiry nothing is queued', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Coffee')));
      await tapAndSettle(tester, inForm(button('Add')));

      expect(find.byType(AddItemForm), findsOneWidget);
      expect(find.text('Write the date as DD/MM/YYYY.'), findsOneWidget);
      expect(await app.queued(tester), isEmpty);
    });

    testAdd('Cancel goes back to the search and queues nothing', (
      tester,
    ) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, onScreen(find.text('Coffee')));
      await tapAndSettle(tester, inForm(button('Cancel')));

      expect(find.byType(AddItemForm), findsNothing);
      expect(find.byType(AddProductScreen), findsOneWidget);
      expect(await app.queued(tester), isEmpty);
    });

    testAdd('a product of Open Food Facts: product.create, then item.add', (
      tester,
    ) async {
      await start(tester);
      lookup.proposals = offProposals;
      await openAdd(tester);
      await search(tester, 'yog');
      await tapAndSettle(tester, button('Search Open Food Facts'));
      await tapAndSettle(tester, onScreen(find.text('Greek yogurt 0%')));
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.create', 'item.add']);
      final productId = ops[0].data['product_id'];
      expect(productId, matches(_uuid));
      expect(ops[0].data, {
        'product_id': productId,
        'barcode': '5200000000001',
        'name': 'Greek yogurt 0%',
        'brand': 'Fage',
        'package_description': '500 g',
      });
      expect(ops[1].data['product_id'], productId);
      expect(ops[1].data['place_id'], id(1));
    });

    testAdd('the product of a barcode: product.create with its fields', (
      tester,
    ) async {
      await start(tester);
      lookup.barcodes = {
        newBarcode: const BarcodeResult(
          barcode: newBarcode,
          found: true,
          name: 'Skyr',
          brand: 'Arla',
        ),
      };
      await openAdd(tester);
      await search(tester, newBarcode);
      await tapAndSettle(tester, onScreen(find.text('Skyr')));
      expect(inForm(find.text('Barcode $newBarcode')), findsOneWidget);
      await addWithDay(tester, '21/12/2026');

      final ops = await app.queued(tester);
      expect(ops[0].type, 'product.create');
      expect(ops[0].data, {
        'product_id': ops[0].data['product_id'],
        'barcode': newBarcode,
        'name': 'Skyr',
        'brand': 'Arla',
      });
      expect(ops[1].type, 'item.add');
    });

    testAdd('by hand: the text is the name, and name, brand and shape are '
        'sent', (tester) async {
      await start(tester);
      await openAdd(tester);
      await search(tester, 'Ricotta');
      await tapAndSettle(tester, button('+ New product by hand'));

      expect(inForm(find.text('New product')), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Name')).controller!.text,
        'Ricotta',
      );
      await type(tester, 'Brand', 'Vallelata');
      await tapAndSettle(
        tester,
        inForm(find.byKey(const ValueKey('shape-tray'))),
      );
      await addWithDay(tester, '10/12/2026');

      final ops = await app.queued(tester);
      expect([for (final op in ops) op.type], ['product.create', 'item.add']);
      expect(ops[0].data, {
        'product_id': ops[1].data['product_id'],
        'name': 'Ricotta',
        'brand': 'Vallelata',
        'shape': 'tray',
      });
    });

    testAdd('a proposal with no name is completed by hand', (tester) async {
      await start(tester);
      lookup.proposals = const [
        ProductProposal(
          barcode: '5200000000003',
          name: '',
          brand: 'Fage',
          quantity: '200 g',
        ),
      ];
      await openAdd(tester);
      await search(tester, 'yog');
      await tapAndSettle(tester, button('Search Open Food Facts'));
      // Shown by its barcode.
      await tapAndSettle(tester, onScreen(find.text('5200000000003')));

      expect(field('Name'), findsOneWidget);
      await addWithDay(tester, '21/12/2026');
      expect(find.byType(AddItemForm), findsOneWidget);
      expect(find.text('Enter a name.'), findsOneWidget);
      expect(await app.queued(tester), isEmpty);

      await type(tester, 'Name', 'Greek yogurt 2%');
      await tapAndSettle(tester, inForm(button('Add')));

      expect(find.byType(AddItemForm), findsNothing);
      final ops = await app.queued(tester);
      expect(ops[0].data, {
        'product_id': ops[1].data['product_id'],
        'barcode': '5200000000003',
        'name': 'Greek yogurt 2%',
        'brand': 'Fage',
        'package_description': '200 g',
      });
      expect(ops[1].type, 'item.add');
    });

    testAdd('the form stays above the keyboard', (tester) async {
      const keyboard = 350.0;
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, button('+ New product by hand'));
      await tester.ensureVisible(field('Day'));
      await tester.pumpAndSettle();
      await tester.tap(field('Day'));
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      final limit = tester.view.physicalSize.height - keyboard;
      expect(tester.getRect(field('Day')).bottom, lessThanOrEqualTo(limit));
      await tester.ensureVisible(inForm(button('Add')));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(inForm(button('Add'))).bottom,
        lessThanOrEqualTo(limit),
      );
    });

    testAdd('by hand: a name is needed', (tester) async {
      await start(tester);
      await openAdd(tester);
      await tapAndSettle(tester, button('+ New product by hand'));
      await addWithDay(tester, '10/12/2026');

      expect(find.byType(AddItemForm), findsOneWidget);
      expect(find.text('Enter a name.'), findsOneWidget);
      expect(await app.queued(tester), isEmpty);
    });
  });

  testAdd('Review Focus 2: a code added offline joins the product another '
      'device made, in one row', (tester) async {
    // The server already has the product with this code, made by another
    // device after this phone last synced.
    final server = FakeSyncServer(state());
    server.applyFromElsewhere([
      PendingOperation(
        id: id(90),
        type: 'product.create',
        occurredAt: '2026-12-07T08:00:00.000Z',
        data: {'product_id': id(13), 'barcode': newBarcode, 'name': 'Yogurt'},
      ),
      PendingOperation(
        id: id(91),
        type: 'item.add',
        occurredAt: '2026-12-07T08:00:01.000Z',
        data: {
          'item_id': id(23),
          'product_id': id(13),
          'place_id': id(1),
          'count': 4,
          'expiry_date': '2026-12-20',
          'expiry_month_only': false,
        },
      ),
    ]);
    final api = SwitchableServer(server);
    late SyncEngine engine;
    await start(
      tester,
      engine: (store) => engine = SyncEngine(store: store, api: api),
    );
    lookup.failure = const LookupUnavailable();

    await openAdd(tester);
    await search(tester, newBarcode);
    expect(
      find.text('Open Food Facts cannot be reached right now'),
      findsOneWidget,
    );
    await tapAndSettle(tester, button('+ New product by hand'));
    expect(inForm(find.text('Barcode $newBarcode')), findsOneWidget);
    await type(tester, 'Name', 'Greek yogurt with honey');
    await addWithDay(tester, '20/12/2026');

    final ops = await app.queued(tester);
    expect(ops[0].type, 'product.create');
    expect(ops[0].data['barcode'], newBarcode);
    expect(ops[0].data['name'], 'Greek yogurt with honey');

    api.online = true;
    await tester.runAsync(() => engine.syncHousehold(home));
    await settle(tester);

    expect(server.results.last.first.reason, 'merged');
    final (server: local, :queue) = (await tester.runAsync(
      () => app.store.stateAndQueue(home),
    ))!;
    expect(queue, isEmpty);
    final shown = shownState(local, queue, now: '2026-12-07T10:00:00Z');
    expect(
      [
        for (final p in shown.products)
          if (p.barcode == newBarcode) p.id,
      ],
      [id(13)],
    );
    final rows = [
      for (final row in pantryView(shown).items)
        if (row.productId == id(13)) row,
    ];
    expect(rows.single.count, 5);
    expect(
      find.descendant(of: find.byType(NotePad), matching: find.text('Yogurt')),
      findsOneWidget,
    );
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    testAdd('the six-pack counters fit at text 2.0 in '
        '${locale.languageCode}', (tester) async {
      await start(tester, locale: locale, scale: 2);
      lookup.barcodes = {
        newBarcode: const BarcodeResult(
          barcode: newBarcode,
          found: true,
          name: 'Beer',
          quantity: '6 x 33 cl',
          shape: PackageShape.bottle,
        ),
      };
      await openAdd(tester);
      await search(tester, newBarcode);
      await tapAndSettle(tester, onScreen(find.text('Beer')));

      expect(find.byType(AddItemForm), findsOneWidget);
      expect(tester.takeException(), isNull);
      final more = inForm(find.byKey(const ValueKey('units-more')));
      await tapAndSettle(tester, more);
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<Text>(inForm(find.byKey(const ValueKey('units-value'))))
            .data,
        '7',
      );
    });
  }

  for (final locale in const [Locale('en'), Locale('it')]) {
    final it = locale.languageCode == 'it';
    testAdd('no overflow at text 2.0 in ${locale.languageCode}', (
      tester,
    ) async {
      await start(tester, locale: locale, scale: 2);
      lookup.proposals = offProposals;
      // Only the sign beside the pad search, so the field keeps its room.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('pad-add')),
          matching: find.text('+'),
        ),
        findsOneWidget,
      );
      await openAdd(tester);
      expect(tester.takeException(), isNull);

      await search(tester, 'yog');
      await tapAndSettle(
        tester,
        button(it ? 'Cerca su Open Food Facts' : 'Search Open Food Facts'),
      );
      expect(tester.takeException(), isNull);
      expect(
        find.text(
          it
              ? 'DATI DA OPEN FOOD FACTS (ODBL)'
              : 'DATA FROM OPEN FOOD FACTS (ODBL)',
        ),
        findsOneWidget,
      );

      await tapAndSettle(tester, onScreen(find.text('Greek yogurt')));
      expect(find.byType(AddItemForm), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tapAndSettle(tester, inForm(button(it ? 'Annulla' : 'Cancel')));

      await tapAndSettle(
        tester,
        button(it ? '+ Nuovo prodotto a mano' : '+ New product by hand'),
      );
      expect(find.byType(AddItemForm), findsOneWidget);
      await tapAndSettle(tester, inForm(button(it ? 'Aggiungi' : 'Add')));
      expect(tester.takeException(), isNull);
    });
  }
}
