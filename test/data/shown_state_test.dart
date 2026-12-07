import 'dart:async';

import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/data/shown_state.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
const now = '2026-12-06T09:00:00.000Z';

PlaceRow place(int n, int position) =>
    PlaceRow(id: id(n), name: 'Place $n', type: 'pantry', position: position);

ProductRow product(int n) => ProductRow(
  id: id(n),
  barcode: null,
  name: 'Product $n',
  brand: null,
  packageDescription: null,
  shape: null,
  resolvedShape: 'generic',
  typicalShelfLifeDays: null,
  openedShelfLifeDays: null,
);

ItemRow item(
  int n, {
  required int productId,
  required int placeId,
  int count = 1,
}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: id(placeId),
  count: count,
  expiryDate: '2026-12-20',
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: false,
  createdAt: '2026-12-01T10:00:00Z',
);

PendingOperation op(int n, String type, Map<String, Object?> data) =>
    PendingOperation(
      id: id(n),
      type: type,
      occurredAt: '2026-12-06T08:00:00Z',
      data: data,
    );

SyncState sixOfMilk() => SyncState(
  places: [place(1, 0)],
  products: [product(10)],
  items: [item(20, productId: 10, placeId: 1, count: 6)],
);

void main() {
  group('shownState', () {
    test('applies the queue to the server state', () {
      final shown = shownState(sixOfMilk(), [
        op(30, 'item.consume', {'item_id': id(20), 'count': 2}),
      ], now: now);

      expect(shown.items.single.count, 4);
      expect(shown.appliedOperationIds, [id(30)]);
    });

    test('an operation the server would reject changes nothing', () {
      final server = sixOfMilk();
      final shown = shownState(server, [
        op(30, 'item.add', {
          'item_id': id(21),
          'product_id': id(10),
          'place_id': id(99),
          'count': 1,
        }),
      ], now: now);

      expect(shown.toJson(), {
        ...server.toJson(),
        'applied_operation_ids': [id(30)],
      });
    });

    test('ignores the applied and other household ids of the server state', () {
      final server = SyncState(
        places: [place(1, 0)],
        products: [product(10)],
        items: [item(20, productId: 10, placeId: 1, count: 6)],
        appliedOperationIds: [id(30)],
        otherHouseholdIds: [id(31)],
      );
      final shown = shownState(server, [
        op(30, 'item.consume', {'item_id': id(20), 'count': 2}),
        op(31, 'item.consume', {'item_id': id(20), 'count': 1}),
      ], now: now);

      expect(shown.items.single.count, 3);
    });

    test('100 products, 300 items and 50 operations take under 100 ms', () {
      final server = SyncState(
        places: [for (var p = 0; p < 4; p++) place(1 + p, p)],
        products: [for (var p = 0; p < 100; p++) product(1000 + p)],
        items: [
          for (var i = 0; i < 300; i++)
            item(
              2000 + i,
              productId: 1000 + i % 100,
              placeId: 1 + i % 4,
              count: 5,
            ),
        ],
      );
      final queue = [
        for (var o = 0; o < 50; o++)
          switch (o % 3) {
            0 => op(5000 + o, 'item.consume', {
              'item_id': id(2000 + o),
              'count': 1,
            }),
            1 => op(5000 + o, 'item.move', {
              'item_id': id(2000 + o),
              'count': 1,
              'place_id': id(1 + (o + 1) % 4),
              'target_item_id': id(6000 + o),
            }),
            _ => op(5000 + o, 'item.add', {
              'item_id': id(7000 + o),
              'product_id': id(1000 + o),
              'place_id': id(1),
              'count': 2,
            }),
          },
      ];

      final stopwatch = Stopwatch()..start();
      final shown = shownState(server, queue, now: now);
      stopwatch.stop();

      // ignore: avoid_print
      print('shownState: ${stopwatch.elapsedMicroseconds / 1000} ms');
      expect(shown.items.length, 300 + 17 + 16);
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
    });
  });

  group('watchShownState', () {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    late AppDatabase db;
    late PantryStore store;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      store = PantryStore(db);
      await store.claimFor(7);
      await store.replaceHouseholds([
        const HouseholdInfo(
          id: home,
          name: 'Home',
          role: 'owner',
          notificationsMuted: false,
          memberCount: 1,
        ),
      ]);
      await store.replaceServerState(home, sixOfMilk(), 1);
    });

    tearDown(() => db.close());

    test('emits again after enqueue and after applyChanges', () async {
      final counts = StreamController<int>();
      final next = StreamIterator(counts.stream);
      final subscription = watchShownState(
        store,
        home,
        clock: () => DateTime.utc(2026, 12, 6, 9),
      ).listen((state) => counts.add(state.items.single.count));

      expect(await next.moveNext(), isTrue);
      expect(next.current, 6);

      await store.enqueue(
        home,
        op(30, 'item.consume', {'item_id': id(20), 'count': 2}),
      );
      expect(await next.moveNext(), isTrue);
      expect(next.current, 4);

      await store.applyChanges(
        home,
        SyncChangesData(
          places: const [],
          products: const [],
          items: [item(20, productId: 10, placeId: 1, count: 5)],
          productAliases: const [],
          deletedPlaceIds: const [],
        ),
        2,
      );
      expect(await next.moveNext(), isTrue);
      expect(next.current, 3);

      await subscription.cancel();
      await next.cancel();
    });

    test('changes of another household do not emit', () async {
      const beach = 'aaaaaaaa-0000-4000-8000-000000000002';
      await store.replaceHouseholds([
        for (final (id, name) in [(home, 'Home'), (beach, 'Beach')])
          HouseholdInfo(
            id: id,
            name: name,
            role: 'owner',
            notificationsMuted: false,
            memberCount: 1,
          ),
      ]);
      await store.replaceServerState(beach, sixOfMilk(), 1);
      final counts = <int>[];
      final subscription = watchShownState(
        store,
        home,
        clock: () => DateTime.utc(2026, 12, 6, 9),
      ).listen((state) => counts.add(state.items.single.count));
      await pumpEventQueue();
      expect(counts, [6]);

      await store.enqueue(
        beach,
        op(30, 'item.consume', {'item_id': id(20), 'count': 2}),
      );
      await store.replaceServerState(beach, sixOfMilk(), 2);
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(counts, [6]);

      await store.enqueue(
        home,
        op(31, 'item.consume', {'item_id': id(20), 'count': 1}),
      );
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      expect(counts, [6, 5]);

      await subscription.cancel();
    });

    test('a sync step shows no state between its writes', () async {
      await store.enqueue(
        home,
        op(30, 'item.consume', {'item_id': id(20), 'count': 2}),
      );
      final counts = <int>[];
      final subscription = watchShownState(
        store,
        home,
        clock: () => DateTime.utc(2026, 12, 6, 9),
      ).listen((state) => counts.add(state.items.single.count));
      await pumpEventQueue();
      expect(counts, [4]);

      // The server consumed 2: the operation leaves the queue and the item
      // becomes 4 in the same step.
      await store.commitSync(
        home,
        droppedOperationIds: [id(30)],
        changes: SyncChangesData(
          places: const [],
          products: const [],
          items: [item(20, productId: 10, placeId: 1, count: 4)],
          productAliases: const [],
          deletedPlaceIds: const [],
        ),
        cursor: 2,
      );
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();

      expect(counts.toSet(), {4});
      expect(counts.length, greaterThan(1));
      expect(await store.pending(home), isEmpty);
      expect(await store.cursor(home), 2);

      await subscription.cancel();
    });

    test(
      'a read made during a sync step sees it whole or not at all',
      () async {
        await store.enqueue(
          home,
          op(30, 'item.consume', {'item_id': id(20), 'count': 2}),
        );

        final step = store.commitSync(
          home,
          droppedOperationIds: [id(30)],
          changes: SyncChangesData(
            places: const [],
            products: const [],
            items: [item(20, productId: 10, placeId: 1, count: 4)],
            productAliases: const [],
            deletedPlaceIds: const [],
          ),
          cursor: 2,
        );
        final seen = <int>[];
        for (var n = 0; n < 20; n++) {
          final (:server, :queue) = await store.stateAndQueue(home);
          seen.add(shownState(server, queue, now: now).items.single.count);
        }
        await step;

        expect(seen.toSet(), {4});
      },
    );
  });
}
