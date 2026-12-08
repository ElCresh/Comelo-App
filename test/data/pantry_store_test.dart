import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
const beach = 'aaaaaaaa-0000-4000-8000-000000000002';

HouseholdInfo household(String id, String name) => HouseholdInfo(
  id: id,
  name: name,
  role: 'owner',
  notificationsMuted: false,
  memberCount: 1,
);

PlaceRow place(int n, String name, int position) =>
    PlaceRow(id: id(n), name: name, type: 'fridge', position: position);

ProductRow product(int n, String name) => ProductRow(
  id: id(n),
  barcode: '8001234567890',
  name: name,
  brand: 'Brand',
  packageDescription: '1 l',
  shape: null,
  resolvedShape: 'bottle',
  typicalShelfLifeDays: 10,
  openedShelfLifeDays: 3,
);

ItemRow item(
  int n, {
  required int productId,
  required int placeId,
  int count = 1,
  bool closed = false,
  String createdAt = '2026-12-01T10:00:00Z',
}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: id(placeId),
  count: count,
  expiryDate: '2026-12-20',
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: closed,
  createdAt: createdAt,
);

SyncState homeState() => SyncState(
  places: [place(1, 'Fridge', 0), place(2, 'Pantry', 1)],
  deletedPlaces: [place(3, 'Cellar', 2)],
  products: [product(10, 'Milk'), product(11, 'Rice')],
  items: [
    item(20, productId: 10, placeId: 1, count: 2),
    item(21, productId: 11, placeId: 2, createdAt: '2026-12-02T10:00:00Z'),
    item(
      22,
      productId: 11,
      placeId: 3,
      closed: true,
      createdAt: '2026-12-03T10:00:00Z',
    ),
  ],
  productAliases: [ProductAliasRow(oldProductId: id(12), productId: id(10))],
);

PendingOperation op(int n, String type, Map<String, Object?> data) =>
    PendingOperation(
      id: id(n),
      type: type,
      occurredAt: '2026-12-06T09:00:00Z',
      data: data,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late PantryStore store;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    await store.claimFor(7);
    await store.replaceHouseholds([
      household(home, 'Home'),
      household(beach, 'Beach'),
    ]);
  });

  tearDown(() => db.close());

  test('a snapshot is read back as it was stored', () async {
    await store.replaceServerState(home, homeState(), 41);

    final state = await store.serverState(home);
    expect(state.toJson(), homeState().toJson());
    expect(await store.cursor(home), 41);
  });

  test('a snapshot replaces the household state and no other', () async {
    await store.replaceServerState(home, homeState(), 41);
    await store.replaceServerState(beach, homeState(), 5);

    final next = SyncState(
      places: [place(4, 'Freezer', 0)],
      products: [product(13, 'Peas')],
      items: [item(23, productId: 13, placeId: 4)],
    );
    await store.replaceServerState(home, next, 42);

    expect((await store.serverState(home)).toJson(), next.toJson());
    expect(await store.cursor(home), 42);
    expect((await store.serverState(beach)).toJson(), homeState().toJson());
    expect(await store.cursor(beach), 5);
  });

  test('a household has no cursor before its first snapshot', () async {
    expect(await store.cursor(home), isNull);
    expect((await store.serverState(home)).toJson(), SyncState().toJson());
  });

  test('server changes carry units_per_package and counts_pieces', () async {
    await store.replaceServerState(home, homeState(), 41);

    await store.applyChanges(
      home,
      SyncChangesData(
        places: const [],
        products: [
          ProductRow.fromJson({
            ...product(10, 'Milk').toJson(),
            'units_per_package': 6,
          }),
        ],
        items: [
          ItemRow.fromJson({
            ...item(20, productId: 10, placeId: 1, count: 12).toJson(),
            'counts_pieces': true,
          }),
        ],
        productAliases: const [],
        deletedPlaceIds: const [],
      ),
      42,
    );

    var state = await store.serverState(home);
    expect(state.products.firstWhere((p) => p.id == id(10)).unitsPerPackage, 6);
    expect(
      state.products.firstWhere((p) => p.id == id(11)).unitsPerPackage,
      isNull,
    );
    expect(state.items.firstWhere((i) => i.id == id(20)).countsPieces, isTrue);
    expect(state.items.firstWhere((i) => i.id == id(21)).countsPieces, isFalse);

    // A change that leaves the fields out, as an older server sends it,
    // stores null and false.
    final bare = {...product(10, 'Milk').toJson()}..remove('units_per_package');
    await store.applyChanges(
      home,
      SyncChangesData(
        places: const [],
        products: [ProductRow.fromJson(bare)],
        items: const [],
        productAliases: const [],
        deletedPlaceIds: const [],
      ),
      43,
    );
    state = await store.serverState(home);
    expect(
      state.products.firstWhere((p) => p.id == id(10)).unitsPerPackage,
      isNull,
    );
  });

  test('changes update items, add closed ones and delete places', () async {
    await store.replaceServerState(home, homeState(), 41);

    await store.applyChanges(
      home,
      SyncChangesData(
        places: const [],
        products: const [],
        items: [
          item(20, productId: 10, placeId: 1, count: 1),
          item(
            24,
            productId: 10,
            placeId: 1,
            closed: true,
            createdAt: '2026-12-04T10:00:00Z',
          ),
        ],
        productAliases: const [],
        deletedPlaceIds: [id(2)],
      ),
      43,
    );

    final state = await store.serverState(home);
    expect(state.places.map((p) => p.id), [id(1)]);
    expect(state.deletedPlaces.map((p) => p.id), [id(2), id(3)]);
    final byId = {for (final i in state.items) i.id: i};
    expect(byId[id(20)]!.count, 1);
    expect(byId[id(24)]!.closed, isTrue);
    expect(byId[id(21)]!.count, 1);
    expect(state.items, hasLength(4));
    expect(await store.cursor(home), 43);
  });

  test(
    'changes restore a deleted place and add products and aliases',
    () async {
      await store.replaceServerState(home, homeState(), 41);

      await store.applyChanges(
        home,
        SyncChangesData(
          places: [place(3, 'Cellar', 2)],
          products: [product(13, 'Peas')],
          items: const [],
          productAliases: [
            ProductAliasRow(oldProductId: id(14), productId: id(13)),
          ],
          deletedPlaceIds: const [],
        ),
        44,
      );

      final state = await store.serverState(home);
      expect(state.places.map((p) => p.id), [id(1), id(2), id(3)]);
      expect(state.deletedPlaces, isEmpty);
      expect(state.products.map((p) => p.id), [id(10), id(11), id(13)]);
      expect(state.productAliases.map((a) => a.oldProductId), [id(12), id(14)]);
    },
  );

  test('the queue keeps the order of insertion', () async {
    await store.enqueue(home, op(33, 'place.update', {'place_id': id(1)}));
    await store.enqueue(home, op(31, 'place.update', {'place_id': id(2)}));
    await store.enqueue(beach, op(35, 'place.update', {'place_id': id(9)}));
    await store.enqueue(home, op(32, 'place.update', {'place_id': id(3)}));

    final all = await store.pending(home);
    expect(all.map((o) => o.id), [id(33), id(31), id(32)]);
    expect(
      all.first.toJson(),
      op(33, 'place.update', {'place_id': id(1)}).toJson(),
    );

    final firstTwo = await store.pending(home, limit: 2);
    expect(firstTwo.map((o) => o.id), [id(33), id(31)]);

    await store.dropPending([id(31), id(35)]);
    expect((await store.pending(home)).map((o) => o.id), [id(33), id(32)]);
    expect(await store.pending(beach), isEmpty);
  });

  test('enqueueAll queues every operation in order, or none', () async {
    await store.enqueue(home, op(31, 'place.update', {'place_id': id(1)}));

    // The second has the id of one already queued: the first is not kept.
    await expectLater(
      store.enqueueAll(home, [
        op(32, 'place.update', {'place_id': id(2)}),
        op(31, 'place.update', {'place_id': id(3)}),
      ]),
      throwsA(anything),
    );
    expect([for (final o in await store.pending(home)) o.id], [id(31)]);

    await store.enqueueAll(home, [
      op(33, 'place.update', {'place_id': id(2)}),
      op(34, 'place.update', {'place_id': id(3)}),
    ]);
    expect(
      [for (final o in await store.pending(home)) o.id],
      [id(31), id(33), id(34)],
    );
  });

  test('remapPending rewrites the merged product ids only', () async {
    await store.enqueue(
      home,
      op(30, 'item.add', {
        'item_id': id(20),
        'product_id': id(12),
        'place_id': id(1),
        'count': 1,
      }),
    );
    await store.enqueue(
      home,
      op(31, 'product.update', {'product_id': id(12), 'name': 'Milk'}),
    );
    await store.enqueue(
      home,
      op(32, 'item.add', {
        'item_id': id(21),
        'product_id': id(11),
        'place_id': id(1),
        'count': 1,
      }),
    );
    await store.enqueue(
      home,
      op(33, 'item.consume', {'item_id': id(20), 'count': 1}),
    );
    await store.enqueue(
      beach,
      op(34, 'product.update', {'product_id': id(12), 'name': 'Milk'}),
    );

    await store.remapPending(home, [
      ProductAliasRow(oldProductId: id(12), productId: id(10)),
    ]);

    final queue = await store.pending(home);
    expect(queue[0].data['product_id'], id(10));
    expect(queue[0].data['count'], 1);
    expect(queue[1].data['product_id'], id(10));
    expect(queue[1].data['name'], 'Milk');
    expect(queue[2].data['product_id'], id(11));
    expect(queue[3].data, {'item_id': id(20), 'count': 1});
    expect((await store.pending(beach)).single.data['product_id'], id(12));
  });

  test('claimFor keeps the data of the same person', () async {
    final empty = PantryStore(AppDatabase(NativeDatabase.memory()));
    expect(await empty.ownerUserId(), isNull);
    await empty.claimFor(7);
    expect(await empty.ownerUserId(), 7);

    await store.replaceServerState(home, homeState(), 41);
    await store.enqueue(
      home,
      op(30, 'item.consume', {'item_id': id(20), 'count': 1}),
    );
    await store.setPreference('active_household', home);

    await store.claimFor(7);

    expect(await store.ownerUserId(), 7);
    expect((await store.serverState(home)).items, hasLength(3));
    expect(await store.pending(home), hasLength(1));
    expect(await store.watchHouseholds().first, hasLength(2));
    expect(await store.preference('active_household'), home);
  });

  test('claimFor wipes the data of another person', () async {
    await store.saveAccount(
      const AccountInfo(userId: 7, name: 'Giulia', email: 'g@example.com'),
      settings,
    );
    await store.replaceServerState(home, homeState(), 41);
    await store.enqueue(
      home,
      op(30, 'item.consume', {'item_id': id(20), 'count': 1}),
    );
    await store.setPreference('active_household', home);

    await store.claimFor(9);

    expect(await store.ownerUserId(), 9);
    expect(await store.account(), isNull);
    expect(await store.watchHouseholds().first, isEmpty);
    expect((await store.serverState(home)).toJson(), SyncState().toJson());
    expect(await store.cursor(home), isNull);
    expect(await store.pending(home), isEmpty);
    expect(await store.preference('active_household'), isNull);
  });

  test('replaceHouseholds removes a household with its data', () async {
    await store.replaceServerState(home, homeState(), 41);
    await store.replaceServerState(beach, homeState(), 5);
    await store.enqueue(
      home,
      op(30, 'item.consume', {'item_id': id(20), 'count': 1}),
    );
    await store.enqueue(
      beach,
      op(31, 'item.consume', {'item_id': id(20), 'count': 1}),
    );

    final renamed = HouseholdInfo(
      id: beach,
      name: 'Sea house',
      role: 'member',
      notificationsMuted: true,
      memberCount: 3,
    );
    final removed = await store.replaceHouseholds([renamed]);

    expect([for (final h in removed) (h.id, h.name)], [(home, 'Home')]);
    final households = await store.watchHouseholds().first;
    expect(households.single.name, 'Sea house');
    expect(households.single.role, 'member');
    expect(households.single.notificationsMuted, isTrue);
    expect(households.single.memberCount, 3);
    expect((await store.serverState(home)).toJson(), SyncState().toJson());
    expect(await store.pending(home), isEmpty);
    expect((await store.serverState(beach)).items, hasLength(3));
    expect(await store.cursor(beach), 5);
    expect(await store.pending(beach), hasLength(1));
  });

  test('replaceHouseholds removes nothing when all are listed', () async {
    final removed = await store.replaceHouseholds([
      household(home, 'Home'),
      household(beach, 'Beach'),
    ]);

    expect(removed, isEmpty);
  });

  test('removeHousehold removes one household with its data', () async {
    await store.replaceServerState(home, homeState(), 41);
    await store.enqueue(
      home,
      op(30, 'item.consume', {'item_id': id(20), 'count': 1}),
    );

    await store.removeHousehold(home);

    expect((await store.watchHouseholds().first).map((h) => h.id), [beach]);
    expect((await store.serverState(home)).toJson(), SyncState().toJson());
    expect(await store.pending(home), isEmpty);
  });

  test('account and settings are stored', () async {
    final settingsStream = store.watchSettings();
    expect(await settingsStream.first, isNull);

    await store.saveAccount(
      const AccountInfo(userId: 7, name: 'Giulia', email: 'g@example.com'),
      settings,
    );

    final account = await store.account();
    expect(account!.userId, 7);
    expect(account.name, 'Giulia');
    expect(account.email, 'g@example.com');
    final saved = (await store.watchSettings().first)!;
    expect(saved.locale, 'it');
    expect(saved.timezone, 'Europe/Rome');
    expect(saved.showcaseThresholdDays, 5);
    expect(saved.notificationsEnabled, isFalse);
    expect(saved.notificationTime, '07:30');
    expect(saved.notificationScope, 'threshold');
    expect(saved.appearance, 'dark');
  });

  test('preferences are stored and cleared', () async {
    expect(await store.preference('active_household'), isNull);
    await store.setPreference('active_household', home);
    expect(await store.preference('active_household'), home);
    await store.setPreference('active_household', null);
    expect(await store.preference('active_household'), isNull);
  });

  test('wipe leaves every table empty', () async {
    await store.saveAccount(
      const AccountInfo(userId: 7, name: 'Giulia', email: 'g@example.com'),
      settings,
    );
    await store.replaceServerState(home, homeState(), 41);
    await store.enqueue(
      home,
      op(30, 'item.consume', {'item_id': id(20), 'count': 1}),
    );
    await store.setPreference('active_household', home);

    await store.wipe();

    for (final table in db.allTables) {
      final count = await db
          .customSelect('SELECT COUNT(*) AS c FROM ${table.actualTableName}')
          .getSingle();
      expect(count.read<int>('c'), 0, reason: table.actualTableName);
    }
    expect(await store.ownerUserId(), isNull);
  });

  group('commitSync', () {
    test('drops answered operations, applies changes and remaps', () async {
      await store.replaceServerState(home, homeState(), 41);
      await store.enqueue(
        home,
        op(30, 'item.consume', {'item_id': id(20), 'count': 1}),
      );
      await store.enqueue(
        home,
        op(31, 'product.update', {'product_id': id(14), 'name': 'Milk'}),
      );

      await store.commitSync(
        home,
        droppedOperationIds: [id(30)],
        changes: SyncChangesData(
          places: const [],
          products: const [],
          items: [item(20, productId: 10, placeId: 1, count: 1)],
          productAliases: [
            ProductAliasRow(oldProductId: id(14), productId: id(10)),
          ],
          deletedPlaceIds: const [],
        ),
        cursor: 42,
        aliases: [ProductAliasRow(oldProductId: id(14), productId: id(10))],
      );

      final (:server, :queue) = await store.stateAndQueue(home);
      expect(server.items.firstWhere((i) => i.id == id(20)).count, 1);
      expect(server.productAliases.map((a) => a.oldProductId), [
        id(12),
        id(14),
      ]);
      expect(queue.single.id, id(31));
      expect(queue.single.data['product_id'], id(10));
      expect(await store.cursor(home), 42);
    });

    test('replaces the state with a snapshot', () async {
      await store.replaceServerState(home, homeState(), 41);
      final next = SyncState(places: [place(4, 'Freezer', 0)]);

      await store.commitSync(
        home,
        droppedOperationIds: const [],
        snapshot: next,
        cursor: 50,
      );

      expect((await store.serverState(home)).toJson(), next.toJson());
      expect(await store.cursor(home), 50);
    });

    test('saves the cursor alone when nothing changed', () async {
      await store.replaceServerState(home, homeState(), 41);
      await store.commitSync(home, droppedOperationIds: const [], cursor: 45);
      expect(await store.cursor(home), 45);
      expect((await store.serverState(home)).toJson(), homeState().toJson());
    });

    test('writes nothing if a part of the step fails', () async {
      await store.replaceServerState(home, homeState(), 41);
      await store.enqueue(
        home,
        op(30, 'item.consume', {'item_id': id(20), 'count': 1}),
      );

      await expectLater(
        store.commitSync(
          'aaaaaaaa-0000-4000-8000-000000000099',
          droppedOperationIds: [id(30)],
          snapshot: SyncState(),
          cursor: 1,
        ),
        throwsStateError,
      );

      expect(await store.pending(home), hasLength(1));
    });

    test('refuses changes and a snapshot together', () {
      expect(
        () => store.commitSync(
          home,
          droppedOperationIds: const [],
          changes: SyncChangesData(
            places: const [],
            products: const [],
            items: const [],
            productAliases: const [],
            deletedPlaceIds: const [],
          ),
          snapshot: SyncState(),
          cursor: 1,
        ),
        throwsArgumentError,
      );
    });
  });

  test('stateAndQueue reads the state and the whole queue', () async {
    await store.replaceServerState(home, homeState(), 41);
    for (var n = 0; n < 3; n++) {
      await store.enqueue(
        home,
        op(30 + n, 'item.consume', {'item_id': id(20), 'count': 1}),
      );
    }
    final (:server, :queue) = await store.stateAndQueue(home);
    expect(server.toJson(), homeState().toJson());
    expect(queue.map((o) => o.id), [id(30), id(31), id(32)]);
  });
}

const settings = AppSettings(
  locale: 'it',
  timezone: 'Europe/Rome',
  showcaseThresholdDays: 5,
  notificationsEnabled: false,
  notificationTime: '07:30',
  notificationScope: 'threshold',
  appearance: 'dark',
);
