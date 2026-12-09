import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/data/shown_state.dart';
import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/domain/place.dart';
import 'package:comelo/pantry/actions.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_scheduler.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
final fridge = id(1);
final freezer = id(2);
final yogurt = id(10);

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

const aucklandSettings = AppSettings(
  locale: 'en',
  timezone: 'Pacific/Auckland',
  showcaseThresholdDays: 3,
  notificationsEnabled: true,
  notificationTime: '18:00',
  notificationScope: 'due_soon',
  appearance: 'system',
);

PlaceRow place(String placeId, String name, String type, int position) =>
    PlaceRow(id: placeId, name: name, type: type, position: position);

ItemRow item(
  int n, {
  required String placeId,
  int count = 1,
  String createdAt = '2026-12-01T08:00:00Z',
}) => ItemRow(
  id: id(n),
  productId: yogurt,
  placeId: placeId,
  count: count,
  expiryDate: '2026-12-20',
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: false,
  createdAt: createdAt,
);

/// Two places, one product and a row of 3 packages in the fridge: identical
/// items of 2 (the oldest) and 1.
SyncState pantry({List<ItemRow> extra = const []}) => SyncState(
  places: [
    place(fridge, 'Fridge', 'fridge', 0),
    place(freezer, 'Freezer', 'freezer', 1),
  ],
  products: [
    ProductRow(
      id: yogurt,
      barcode: null,
      name: 'Yogurt',
      brand: null,
      packageDescription: null,
      shape: null,
      resolvedShape: 'jar',
      typicalShelfLifeDays: null,
      openedShelfLifeDays: null,
    ),
  ],
  items: [
    item(20, placeId: fridge, count: 2, createdAt: '2026-12-01T08:00:00Z'),
    item(21, placeId: fridge, count: 1, createdAt: '2026-12-02T08:00:00Z'),
    ...extra,
  ],
);

/// Records the syncs asked for.
class _FakeScheduler implements SyncScheduler {
  final List<String> requested = [];

  @override
  void requestSoon(String householdId) => requested.add(householdId);

  @override
  Future<void> syncAll() async {}

  @override
  void start() {}

  @override
  void stop() {}

  @override
  void discardRunning() {}
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tz.initializeTimeZones();

  late AppDatabase db;
  late PantryStore store;
  late _FakeScheduler scheduler;
  // 7 December, 15:00 in UTC: already 8 December in Auckland.
  var now = DateTime.utc(2026, 12, 7, 15, 0, 30, 123, 456);
  late PantryActions actions;

  Future<void> setUp0(SyncState state) async {
    await store.replaceHouseholds([
      const HouseholdInfo(
        id: home,
        name: 'Home',
        role: 'owner',
        notificationsMuted: false,
        memberCount: 1,
      ),
    ]);
    await store.saveAccount(
      const AccountInfo(userId: 1, name: 'Anna', email: 'anna@example.com'),
      aucklandSettings,
    );
    await store.replaceServerState(home, state, 1);
  }

  Future<SyncState> shown() async {
    final (:server, :queue) = await store.stateAndQueue(home);
    return shownState(server, queue, now: '2026-12-07T15:00:00.000Z');
  }

  Future<List<PantryItem>> rows() async => pantryView(await shown()).items;

  Future<PantryItem> fridgeRow() async =>
      (await rows()).singleWhere((r) => r.placeId == fridge && !r.opened);

  Future<List<PendingOperation>> queue() => store.pending(home);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    scheduler = _FakeScheduler();
    now = DateTime.utc(2026, 12, 7, 15, 0, 30, 123, 456);
    actions = PantryActions(
      store: store,
      scheduler: scheduler,
      householdId: home,
      clock: () => now,
    );
    await setUp0(pantry());
  });

  tearDown(() => db.close());

  group('the row', () {
    test('knows its product, its items oldest first and if opened', () async {
      final row = await fridgeRow();
      expect(row.id, id(20));
      expect(row.itemIds, [id(20), id(21)]);
      expect(row.productId, yogurt);
      expect(row.opened, isFalse);
      expect(row.count, 3);
    });
  });

  group('consume', () {
    test('queues item.consume on the oldest item', () async {
      final ids = await actions.consume(await fridgeRow(), 2);

      final ops = await queue();
      expect(ops, hasLength(1));
      expect(ids, [ops.single.id]);
      expect(ops.single.id, matches(_uuid));
      expect(ops.single.type, 'item.consume');
      expect(ops.single.occurredAt, '2026-12-07T15:00:30.123Z');
      expect(ops.single.data, {'item_id': id(20), 'count': 2});
      expect((await fridgeRow()).count, 1);
      expect(scheduler.requested, [home]);
    });

    test('discard and remove queue their own types', () async {
      await actions.discard(await fridgeRow(), 1);
      await actions.remove(await fridgeRow(), 1);

      expect((await queue()).map((o) => o.type), [
        'item.discard',
        'item.remove',
      ]);
      expect((await fridgeRow()).count, 1);
    });

    test('a count of 0 or more than the row throws ArgumentError', () async {
      final row = await fridgeRow();
      await expectLater(actions.consume(row, 0), throwsArgumentError);
      await expectLater(actions.discard(row, 4), throwsArgumentError);
      await expectLater(actions.move(row, 4, freezer), throwsArgumentError);
      expect(await queue(), isEmpty);
      expect(scheduler.requested, isEmpty);
    });
  });

  group('addToItem', () {
    test('addToItem adds to the existing item', () async {
      final state = pantry();
      await setUp0(
        SyncState(
          places: state.places,
          products: state.products,
          items: [item(30, placeId: fridge, count: 8)],
        ),
      );
      final row = await fridgeRow();
      expect(row.count, 8);

      final ids = await actions.addToItem(row, 8);

      final ops = await queue();
      expect(ops, hasLength(1));
      expect(ids, [ops.single.id]);
      expect(ops.single.type, 'item.add');
      expect(ops.single.data, {
        'item_id': row.id,
        'product_id': row.productId,
        'place_id': row.placeId,
        'count': 8,
      });
      final all = await rows();
      expect(all, hasLength(1));
      expect(all.single.count, 16);
      expect(scheduler.requested, [home]);
    });

    test('a count below 1 throws ArgumentError', () async {
      await expectLater(
        actions.addToItem(await fridgeRow(), 0),
        throwsArgumentError,
      );
      expect(await queue(), isEmpty);
    });
  });

  group('open', () {
    test('opens a package today in the time zone of the account', () async {
      await actions.open(await fridgeRow(), shelfLifeDays: 3);

      final op = (await queue()).single;
      expect(op.type, 'item.open');
      expect(op.data['item_id'], id(20));
      expect(op.data['new_item_id'], matches(_uuid));
      // Still 7 December in UTC.
      expect(op.data['opened_on'], '2026-12-08');
      expect(op.data['opened_shelf_life_days'], 3);

      final all = await rows();
      final opened = all.singleWhere((r) => r.opened);
      expect(opened.id, op.data['new_item_id']);
      expect(opened.count, 1);
      expect(opened.itemIds, [opened.id]);
      expect((await fridgeRow()).count, 2);
    });

    test('without a shelf life the field is left out', () async {
      await actions.open(await fridgeRow(), shelfLifeDays: null);

      final data = (await queue()).single.data;
      expect(data.containsKey('opened_shelf_life_days'), isFalse);
    });
  });

  group('move', () {
    test('to a place without an identical item uses a new target', () async {
      await actions.move(await fridgeRow(), 1, freezer);

      final op = (await queue()).single;
      expect(op.type, 'item.move');
      expect(op.data['item_id'], id(20));
      expect(op.data['count'], 1);
      expect(op.data['place_id'], freezer);
      final target = op.data['target_item_id'] as String;
      expect(target, matches(_uuid));
      expect(target, isNot(anyOf(id(20), id(21))));
      final moved = (await rows()).singleWhere((r) => r.placeId == freezer);
      expect(moved.id, target);
      expect((await fridgeRow()).count, 2);
    });

    test('to a place with an identical item uses its id', () async {
      await store.replaceServerState(
        home,
        pantry(extra: [item(22, placeId: freezer, count: 4)]),
        2,
      );

      await actions.move(await fridgeRow(), 1, freezer);

      expect((await queue()).single.data['target_item_id'], id(22));
      final moved = (await rows()).singleWhere((r) => r.placeId == freezer);
      expect(moved.count, 5);
    });
  });

  group('moveTarget', () {
    test('skips opened and closed items and other expiries', () {
      ItemRow at(
        int n, {
        String expiry = '2026-12-20',
        String? openedOn,
        bool closed = false,
        bool countsPieces = false,
      }) => ItemRow(
        id: id(n),
        productId: yogurt,
        placeId: freezer,
        count: 1,
        expiryDate: expiry,
        expiryMonthOnly: false,
        openedOn: openedOn,
        openedShelfLifeDays: null,
        closed: closed,
        countsPieces: countsPieces,
        createdAt: '2026-12-01T08:00:00Z',
      );
      final state = pantry(
        extra: [
          at(30, openedOn: '2026-12-05'),
          at(31, closed: true),
          at(32, expiry: '2026-12-21'),
          at(34, countsPieces: true),
        ],
      );
      final source = state.items.first;

      final target = moveTarget(state, source, freezer);
      expect(target, matches(_uuid));
      expect(target, isNot(anyOf(id(30), id(31), id(32), id(34))));

      final withIdentical = pantry(extra: [at(33)]);
      expect(moveTarget(withIdentical, source, freezer), id(33));
    });
  });

  group('products and items', () {
    test('addNewProduct queues product.create, then item.add', () async {
      final ids = await actions.addNewProduct(
        const NewProduct(name: 'Rice', brand: 'Acme', shape: PackageShape.bag),
        placeId: fridge,
        count: 2,
        expiry: const ExpiryMonth(2027, 2),
      );

      final ops = await queue();
      expect(ids, [for (final o in ops) o.id]);
      expect(ops.map((o) => o.type), ['product.create', 'item.add']);
      final productId = ops[0].data['product_id'];
      expect(ops[0].data, {
        'product_id': productId,
        'name': 'Rice',
        'brand': 'Acme',
        'shape': 'bag',
      });
      expect(ops[1].data, {
        'item_id': ops[1].data['item_id'],
        'product_id': productId,
        'place_id': fridge,
        'count': 2,
        'expiry_date': '2027-02-01',
        'expiry_month_only': true,
      });
      final rice = (await rows()).singleWhere((r) => r.name == 'Rice');
      expect(rice.count, 2);
      expect(rice.expiry!.monthOnly, isTrue);
      expect(scheduler.requested, [home]);
    });

    test('addItem with a day queues the date without month only', () async {
      await actions.addItem(
        productId: yogurt,
        placeId: freezer,
        count: 1,
        expiry: ExpiryDay(DateTime(2027, 1, 5)),
      );

      final data = (await queue()).single.data;
      expect(data['expiry_date'], '2027-01-05');
      expect(data['expiry_month_only'], false);
    });

    test('updateProduct queues only the fields given', () async {
      await actions.updateProduct(
        yogurt,
        const ProductChanges(shape: Field(PackageShape.jar)),
      );

      final op = (await queue()).single;
      expect(op.type, 'product.update');
      expect(op.data, {'product_id': yogurt, 'shape': 'jar'});
    });

    test('updateProduct clears the brand and the shape with null', () async {
      await actions.updateProduct(
        yogurt,
        const ProductChanges(brand: Field(null), shape: Field(null)),
      );

      expect((await queue()).single.data, {
        'product_id': yogurt,
        'brand': null,
        'shape': null,
      });
    });

    test('updateProduct clears the barcode and the shelf lives', () async {
      await actions.updateProduct(
        yogurt,
        const ProductChanges(
          barcode: Field(null),
          packageDescription: Field(null),
          typicalShelfLifeDays: Field(null),
          openedShelfLifeDays: Field(null),
        ),
      );

      expect((await queue()).single.data, {
        'product_id': yogurt,
        'barcode': null,
        'package_description': null,
        'typical_shelf_life_days': null,
        'opened_shelf_life_days': null,
      });
    });

    test('the name is never cleared: null leaves it out', () async {
      await actions.updateProduct(
        yogurt,
        const ProductChanges(name: null, brand: Field('Acme')),
      );

      expect((await queue()).single.data, {
        'product_id': yogurt,
        'brand': 'Acme',
      });
    });

    test('an empty name is refused and nothing is queued', () async {
      await expectLater(
        actions.updateProduct(yogurt, const ProductChanges(name: '')),
        throwsArgumentError,
      );
      expect(await queue(), isEmpty);
    });

    test('updateItem without an expiry clears it', () async {
      await actions.updateItem(await fridgeRow(), expiry: const NoExpiry());

      final op = (await queue()).first;
      expect(op.type, 'item.update');
      expect(op.data, {
        'item_id': id(20),
        'expiry_date': null,
        'expiry_month_only': false,
      });
      expect((await fridgeRow()).expiry, isNull);
    });

    test('updateItem changes every item of the row', () async {
      final ids = await actions.updateItem(
        await fridgeRow(),
        expiry: ExpiryDay(DateTime(2027, 1, 5)),
      );

      final ops = await queue();
      expect(ids, [for (final o in ops) o.id]);
      expect(ops.map((o) => o.type), ['item.update', 'item.update']);
      expect(ops.map((o) => o.data['item_id']), [id(20), id(21)]);
      for (final o in ops) {
        expect(o.data['expiry_date'], '2027-01-05');
        expect(o.data['expiry_month_only'], false);
      }
      final row = (await rows()).single;
      expect(row.count, 3);
      expect(row.itemIds, [id(20), id(21)]);
      expect(row.expiry!.date, DateTime(2027, 1, 5));
      expect(scheduler.requested, [home]);
    });

    test('updateItem clears the shelf life of an opened item', () async {
      await actions.open(await fridgeRow(), shelfLifeDays: 3);
      final opened = (await rows()).singleWhere((r) => r.opened);

      await actions.updateItem(opened, openedShelfLifeDays: const Field(null));

      expect((await queue()).last.data, {
        'item_id': opened.id,
        'opened_shelf_life_days': null,
      });
    });

    test('updateItem leaves out the fields not given', () async {
      await actions.open(await fridgeRow(), shelfLifeDays: 3);
      final opened = (await rows()).singleWhere((r) => r.opened);

      await actions.updateItem(opened, openedOn: '2026-12-06');

      expect((await queue()).last.data, {
        'item_id': opened.id,
        'opened_on': '2026-12-06',
      });
    });

    test('an operation the contract refuses is never queued', () async {
      await expectLater(
        actions.addNewProduct(
          const NewProduct(name: ''),
          placeId: fridge,
          count: 1,
        ),
        throwsArgumentError,
      );
      expect(await queue(), isEmpty);
      expect(scheduler.requested, isEmpty);
    });
  });

  group('multipacks', () {
    test('adding 2 packages of a 4-piece product queues count 8 with '
        'counts_pieces', () async {
      await actions.addItem(
        productId: yogurt,
        placeId: freezer,
        count: 2,
        unitsPerPackage: 4,
      );

      final data = (await queue()).single.data;
      expect(data['count'], 8);
      expect(data['counts_pieces'], isTrue);
      final row = (await rows()).singleWhere((r) => r.placeId == freezer);
      expect(row.countsPieces, isTrue);
      expect(row.count, 8);
    });

    test('1 piece, or not decided, adds plain packages', () async {
      await actions.addItem(
        productId: yogurt,
        placeId: freezer,
        count: 2,
        unitsPerPackage: 1,
      );
      await actions.addItem(productId: yogurt, placeId: freezer, count: 3);

      for (final op in await queue()) {
        expect(op.data.containsKey('counts_pieces'), isFalse);
      }
      expect((await queue()).map((o) => o.data['count']), [2, 3]);
    });

    test('a new multipack product is created with the pieces, then added as '
        'pieces', () async {
      await actions.addNewProduct(
        const NewProduct(name: 'Beer', unitsPerPackage: 6),
        placeId: fridge,
        count: 2,
      );

      final ops = await queue();
      expect(ops[0].data['units_per_package'], 6);
      expect(ops[1].data['count'], 12);
      expect(ops[1].data['counts_pieces'], isTrue);
    });

    test('a new product with 1 piece sends the 1 and plain packages', () async {
      await actions.addNewProduct(
        const NewProduct(name: 'Beer', unitsPerPackage: 1),
        placeId: fridge,
        count: 2,
      );

      final ops = await queue();
      expect(ops[0].data['units_per_package'], 1);
      expect(ops[1].data['count'], 2);
      expect(ops[1].data.containsKey('counts_pieces'), isFalse);
    });

    test(
      'updateProduct sends the pieces per package only when given',
      () async {
        await actions.updateProduct(
          yogurt,
          const ProductChanges(unitsPerPackage: 6),
        );
        await actions.updateProduct(yogurt, const ProductChanges());

        expect((await queue()).single.data, {
          'product_id': yogurt,
          'units_per_package': 6,
        });
      },
    );

    test('split queues one item.split per item of the row', () async {
      final row = await fridgeRow();
      final ids = await actions.split(row, 4);

      final ops = await queue();
      expect(ids, [for (final o in ops) o.id]);
      expect(ops.map((o) => o.type), ['item.split', 'item.split']);
      expect(ops.map((o) => o.data['item_id']), [id(20), id(21)]);
      expect(ops.map((o) => o.data['units_per_package']), [4, 4]);
      final fresh = [for (final o in ops) o.data['new_item_id']];
      expect(fresh, everyElement(matches(_uuid)));
      expect(fresh.toSet(), hasLength(2));
      expect(scheduler.requested, [home]);
      // Shown at once: 3 packages are 12 pieces.
      final split = await fridgeRow();
      expect(split.countsPieces, isTrue);
      expect(split.count, 12);
    });

    test('split takes the items the row has by then', () async {
      final row = await fridgeRow();
      await store.replaceServerState(
        home,
        pantry(extra: [item(22, placeId: fridge, count: 2)]),
        2,
      );
      await actions.split(row, 4);

      expect((await queue()).map((o) => o.data['item_id']).toSet(), {
        id(20),
        id(21),
        id(22),
      });
    });

    test(
      'split uses the number it is given, not the one of the product',
      () async {
        await actions.updateProduct(
          yogurt,
          const ProductChanges(unitsPerPackage: 6),
        );
        await actions.split(await fridgeRow(), 4);

        expect((await queue()).last.data['units_per_package'], 4);
      },
    );

    test(
      'split of an opened package: 1 opened piece, the rest closed',
      () async {
        await store.replaceServerState(
          home,
          pantry(
            extra: [
              ItemRow(
                id: id(22),
                productId: yogurt,
                placeId: fridge,
                count: 1,
                expiryDate: '2026-12-20',
                expiryMonthOnly: false,
                openedOn: '2026-12-05',
                openedShelfLifeDays: 3,
                closed: false,
                createdAt: '2026-12-03T08:00:00Z',
              ),
            ],
          ),
          2,
        );
        final opened = (await rows()).singleWhere((r) => r.opened);
        await actions.split(opened, 4);

        final after = await rows();
        final pieces = after.where((r) => r.countsPieces).toList();
        expect(pieces.map((r) => (r.opened, r.count)).toSet(), {
          (true, 1),
          (false, 3),
        });
      },
    );

    test('split refuses a row of pieces and a number out of 2 to 99', () async {
      await actions.split(await fridgeRow(), 4);
      await expectLater(
        () async => actions.split(await fridgeRow(), 4),
        throwsStateError,
      );
      await store.replaceServerState(home, pantry(), 2);
      for (final bad in [1, 100]) {
        await expectLater(
          () async => actions.split(await fridgeRow(), bad),
          throwsArgumentError,
        );
      }
    });
  });

  group('places', () {
    test('createPlace goes after the last place', () async {
      await actions.createPlace('Cellar', PlaceType.other);

      final op = (await queue()).single;
      expect(op.type, 'place.create');
      expect(op.data, {
        'place_id': op.data['place_id'],
        'name': 'Cellar',
        'type': 'other',
        'position': 2,
      });
    });

    test('updatePlace queues only the fields given', () async {
      await actions.updatePlace(freezer, name: 'Big freezer');

      expect((await queue()).single.data, {
        'place_id': freezer,
        'name': 'Big freezer',
      });
    });

    test('deletePlace of an empty place is queued', () async {
      await actions.deletePlace(freezer);

      final op = (await queue()).single;
      expect(op.type, 'place.delete');
      expect(op.data, {'place_id': freezer});
    });

    test('deletePlace of a place with items throws StateError', () async {
      await expectLater(actions.deletePlace(fridge), throwsStateError);
      expect(await queue(), isEmpty);
      expect(scheduler.requested, isEmpty);
    });
  });

  group('the operations of one gesture', () {
    /// The database refuses to queue an operation [when] matches it (SQL
    /// over the new row), as a full disk or a crash would midway.
    Future<void> failQueueing(String when) => db.customStatement(
      'CREATE TRIGGER fail_queueing BEFORE INSERT ON pending_operations '
      "WHEN $when BEGIN SELECT RAISE(ABORT, 'queue unavailable'); END",
    );

    test('a new product is queued with its item or not at all', () async {
      await failQueueing("NEW.type = 'item.add'");

      await expectLater(
        actions.addNewProduct(
          const NewProduct(name: 'Ricotta'),
          placeId: fridge,
          count: 1,
        ),
        throwsA(anything),
      );

      expect(await queue(), isEmpty);
      expect(scheduler.requested, isEmpty);
    });

    test('the updates of every item of a row go together', () async {
      await failQueueing("NEW.data_json LIKE '%${id(21)}%'");

      await expectLater(
        actions.updateItem(
          await fridgeRow(),
          expiry: ExpiryDay(DateTime(2027, 1, 5)),
        ),
        throwsA(anything),
      );

      expect(await queue(), isEmpty);
    });

    test('reorderPlaces queues every new position in one go', () async {
      final ids = await actions.reorderPlaces({freezer: 0, fridge: 1});

      final ops = await queue();
      expect(ids, [for (final o in ops) o.id]);
      expect(ops.map((o) => o.data), [
        {'place_id': freezer, 'position': 0},
        {'place_id': fridge, 'position': 1},
      ]);
      expect(scheduler.requested, [home]);
    });

    test('a reorder that fails midway queues no position', () async {
      await failQueueing("NEW.data_json LIKE '%$fridge%'");

      await expectLater(
        actions.reorderPlaces({freezer: 0, fridge: 1}),
        throwsA(anything),
      );

      expect(await queue(), isEmpty);
    });
  });

  group('pantryActionsProvider', () {
    test('throws StateError without an active household', () async {
      final c = ProviderContainer(
        overrides: [
          pantryStoreProvider.overrideWithValue(
            PantryStore(AppDatabase(NativeDatabase.memory())),
          ),
          syncSchedulerProvider.overrideWithValue(_FakeScheduler()),
        ],
      );
      addTearDown(c.dispose);
      await c.read(activeHouseholdProvider.future);

      expect(() => c.read(pantryActionsProvider), throwsStateError);
    });

    test('acts on the active household', () async {
      final c = ProviderContainer(
        overrides: [
          pantryStoreProvider.overrideWithValue(store),
          syncSchedulerProvider.overrideWithValue(scheduler),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(c.dispose);
      await c.read(activeHouseholdProvider.future);

      await c.read(pantryActionsProvider).consume(await fridgeRow(), 1);

      expect((await queue()).single.data['item_id'], id(20));
      expect(scheduler.requested, [home]);
    });
  });
}
