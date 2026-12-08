import 'dart:async';

import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/data/shown_state.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
const yogurtBarcode = '4006381333931';

ProductRow product(int n, String name, {String? barcode}) => ProductRow(
  id: id(n),
  barcode: barcode,
  name: name,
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
  int placeId = 1,
  required int count,
  String expiryDate = '2026-12-20',
  bool closed = false,
  String createdAt = '2026-12-01T10:00:00Z',
}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: id(placeId),
  count: count,
  expiryDate: expiryDate,
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: closed,
  createdAt: createdAt,
);

/// Fridge (1), yogurt (10, with a barcode), rice (11); 4 yogurts (20) and
/// one bag of rice (21).
SyncState serverStart() => SyncState(
  places: [PlaceRow(id: id(1), name: 'Fridge', type: 'fridge', position: 0)],
  products: [
    product(10, 'Yogurt', barcode: yogurtBarcode),
    product(11, 'Rice'),
  ],
  items: [
    item(20, productId: 10, count: 4),
    item(21, productId: 11, count: 1, expiryDate: '2027-03-01'),
  ],
);

var _opTime = 0;

PendingOperation op(int n, String type, Map<String, Object?> data) {
  _opTime++;
  return PendingOperation(
    id: id(n),
    type: type,
    occurredAt: DateTime.utc(2026, 12, 7, 8, 0, _opTime).toIso8601String(),
    data: data,
  );
}

PendingOperation consume(int n, int itemId, int count) =>
    op(n, 'item.consume', {'item_id': id(itemId), 'count': count});

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late PantryStore store;
  late FakeSyncServer server;
  late SyncEngine engine;
  late List<(String, Object)> logged;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    await store.claimFor(7);
    await store.replaceHouseholds([
      HouseholdInfo(
        id: home,
        name: 'Home',
        role: 'owner',
        notificationsMuted: false,
        memberCount: 2,
      ),
    ]);
    server = FakeSyncServer(serverStart(), cursor: 5);
    logged = [];
    engine = SyncEngine(
      store: store,
      api: server,
      log: (message, error, _) => logged.add((message, error)),
    );
  });

  tearDown(() => db.close());

  Future<SyncState> shown() async {
    final (:server, :queue) = await store.stateAndQueue(home);
    return shownState(server, queue, now: '2026-12-07T10:00:00Z');
  }

  ItemRow? shownItem(SyncState state, int n) {
    for (final i in state.items) {
      if (i.id == id(n)) return i;
    }
    return null;
  }

  Future<Map<String, Object?>> serverSnapshotJson() async =>
      (await server.snapshot(home)).state.toJson();

  test('first access stores the snapshot and the cursor', () async {
    final result = await engine.syncHousehold(home);

    expect(result, isA<Synced>());
    expect(server.snapshots, 1);
    expect(
      (await store.serverState(home)).toJson(),
      await serverSnapshotJson(),
    );
    expect(await store.cursor(home), server.cursor);
    expect((await shown()).toJson(), await serverSnapshotJson());
  });

  test(
    'three queued operations are sent in order and leave the queue',
    () async {
      await engine.syncHousehold(home);
      final ops = [
        op(30, 'place.create', {
          'place_id': id(2),
          'name': 'Pantry',
          'type': 'pantry',
          'position': 1,
        }),
        op(31, 'item.add', {
          'item_id': id(22),
          'product_id': id(11),
          'place_id': id(2),
          'count': 3,
        }),
        consume(32, 20, 1),
      ];
      for (final o in ops) {
        await store.enqueue(home, o);
      }

      expect(await engine.syncHousehold(home), isA<Synced>());

      expect(server.requests.last.map((o) => o.id), [id(30), id(31), id(32)]);
      expect(await store.pending(home), isEmpty);
      final serverItems = {for (final i in server.state.items) i.id: i};
      expect(serverItems[id(20)]!.count, 3);
      expect(serverItems[id(22)]!.count, 3);
      expect(server.state.places.map((p) => p.id), [id(1), id(2)]);
      expect(
        (await store.serverState(home)).toJson(),
        await serverSnapshotJson(),
      );
      expect(await store.cursor(home), server.cursor);
    },
  );

  test('1200 operations go in requests of 500, 500 and 200', () async {
    server.resetTo(
      SyncState(
        places: serverStart().places,
        products: serverStart().products,
        items: [item(20, productId: 10, count: 2000)],
      ),
      cursor: 5,
    );
    await engine.syncHousehold(home);
    for (var n = 0; n < 1200; n++) {
      await store.enqueue(home, consume(1000 + n, 20, 1));
    }

    expect(await engine.syncHousehold(home), isA<Synced>());

    final sizes = server.requests.skip(1).map((r) => r.length);
    expect(sizes, [500, 500, 200]);
    expect(server.requests[1].first.id, id(1000));
    expect(server.requests[3].last.id, id(2199));
    expect(await store.pending(home, limit: null), isEmpty);
    expect(shownItem(await shown(), 20)!.count, 800);
  });

  test(
    'a failure midway keeps what was answered and the rest queued',
    () async {
      server.resetTo(
        SyncState(
          places: serverStart().places,
          products: serverStart().products,
          items: [item(20, productId: 10, count: 2000)],
        ),
        cursor: 5,
      );
      await engine.syncHousehold(home);
      for (var n = 0; n < 1200; n++) {
        await store.enqueue(home, consume(1000 + n, 20, 1));
      }
      server.failOnRequest(2, const NetworkFailure());

      expect(await engine.syncHousehold(home), isA<SyncOffline>());

      // The first 500 were answered and stored with their cursor.
      expect(server.requests.skip(1).map((r) => r.length), [500]);
      final left = await store.pending(home, limit: null);
      expect(left, hasLength(700));
      expect(left.first.id, id(1500));
      expect(await store.cursor(home), server.cursor);
      expect(shownItem(await shown(), 20)!.count, 800);
      expect(server.state.items.single.count, 1500);

      expect(await engine.syncHousehold(home), isA<Synced>());
      expect(await store.pending(home, limit: null), isEmpty);
      expect(server.state.items.single.count, 800);
      expect(shownItem(await shown(), 20)!.count, 800);
    },
  );

  test(
    'an answer without the results of the operations sent is offline',
    () async {
      await engine.syncHousehold(home);
      await store.enqueue(home, consume(60, 20, 1));
      server.dropNextResults = true;

      expect(await engine.syncHousehold(home), isA<SyncOffline>());
      expect((await store.pending(home)).map((o) => o.id), [id(60)]);
      expect(logged, isNotEmpty);

      // Sent again, the operation is a duplicate and leaves the queue.
      expect(await engine.syncHousehold(home), isA<Synced>());
      expect(await store.pending(home), isEmpty);
      expect(server.state.items.first.count, 3);
    },
  );

  test('dispose closes the outcomes', () async {
    final done = Completer<void>();
    engine.outcomes.listen(null, onDone: done.complete);

    await engine.dispose();

    await done.future.timeout(const Duration(seconds: 1));
  });

  test('an operation made during the request stays queued and shown', () async {
    await engine.syncHousehold(home);
    await store.enqueue(home, consume(40, 20, 1));
    server.duringNextRequest = () => store.enqueue(home, consume(41, 20, 1));

    expect(await engine.syncHousehold(home), isA<Synced>());

    expect(server.requests.last.map((o) => o.id), [id(40)]);
    expect((await store.pending(home)).map((o) => o.id), [id(41)]);
    expect(shownItem(await store.serverState(home), 20)!.count, 3);
    expect(shownItem(await shown(), 20)!.count, 2);
  });

  test('a batch applied but not answered is counted once', () async {
    await engine.syncHousehold(home);
    await store.enqueue(home, consume(42, 20, 1));
    server.failAfterApply = const NetworkFailure();

    expect(await engine.syncHousehold(home), isA<SyncOffline>());
    expect((await store.pending(home)).map((o) => o.id), [id(42)]);
    expect(shownItem(await shown(), 20)!.count, 3);

    expect(await engine.syncHousehold(home), isA<Synced>());

    expect(server.requests.last.map((o) => o.id), [id(42)]);
    expect(server.results.last.single.status, OperationStatus.duplicate);
    expect(await store.pending(home), isEmpty);
    expect(shownItem(server.state, 20)!.count, 3);
    expect(shownItem(await store.serverState(home), 20)!.count, 3);
    expect(shownItem(await shown(), 20)!.count, 3);
  });

  test('invalid_cursor reloads the snapshot and sends the queue', () async {
    // The device state has a closed item and a cursor the server never
    // gave out.
    final old = SyncState(
      places: serverStart().places,
      products: serverStart().products,
      items: [
        ...serverStart().items,
        item(29, productId: 11, count: 0, closed: true),
      ],
    );
    await store.replaceServerState(home, old, 99);
    await store.enqueue(home, consume(43, 20, 1));
    await store.enqueue(
      home,
      op(44, 'place.create', {
        'place_id': id(3),
        'name': 'Freezer',
        'type': 'freezer',
        'position': 1,
      }),
    );

    expect(await engine.syncHousehold(home), isA<Synced>());

    expect(server.snapshots, 1);
    expect(server.requests.single.map((o) => o.id), [id(43), id(44)]);
    expect(await store.pending(home), isEmpty);
    final state = await store.serverState(home);
    expect(shownItem(state, 29), isNull);
    expect(shownItem(state, 20)!.count, 3);
    expect(state.places.map((p) => p.id), [id(1), id(3)]);
    expect(await store.cursor(home), server.cursor);
  });

  test('a second invalid_cursor in a row is reported as offline', () async {
    await store.replaceServerState(home, serverStart(), 99);
    await store.enqueue(home, consume(45, 20, 1));
    // The snapshot gives a cursor that the server then refuses again.
    final refusing = _RefusingServer(server);
    final result = await SyncEngine(
      store: store,
      api: refusing,
    ).syncHousehold(home);

    expect(result, isA<SyncOffline>());
    expect(refusing.snapshots, 1);
    expect((await store.pending(home)).map((o) => o.id), [id(45)]);
  });

  test('the alias of a merged product rewrites the next operation', () async {
    await engine.syncHousehold(home);
    await store.enqueue(
      home,
      op(46, 'product.create', {
        'product_id': id(12),
        'barcode': yogurtBarcode,
        'name': 'Greek yogurt',
      }),
    );

    expect(await engine.syncHousehold(home), isA<Synced>());
    expect(server.results.last.single.reason, 'merged');
    expect((await store.serverState(home)).productAliases.single.toJson(), {
      'old_product_id': id(12),
      'product_id': id(10),
    });

    await store.enqueue(
      home,
      op(47, 'item.add', {
        'item_id': id(23),
        'product_id': id(12),
        'place_id': id(1),
        'count': 2,
        'expiry_date': '2026-12-28',
      }),
    );

    expect(await engine.syncHousehold(home), isA<Synced>());

    final sent = server.requests.last.single;
    expect(sent.id, id(47));
    expect(sent.data['product_id'], id(10));
    expect(shownItem(server.state, 23)!.productId, id(10));
    expect(shownItem(await shown(), 23)!.productId, id(10));
  });

  test(
    'an operation made during the merge is rewritten by the alias',
    () async {
      await engine.syncHousehold(home);
      await store.enqueue(
        home,
        op(48, 'product.create', {
          'product_id': id(12),
          'barcode': yogurtBarcode,
          'name': 'Greek yogurt',
        }),
      );
      server.duringNextRequest = () => store.enqueue(
        home,
        op(49, 'item.add', {
          'item_id': id(24),
          'product_id': id(12),
          'place_id': id(1),
          'count': 1,
        }),
      );

      expect(await engine.syncHousehold(home), isA<Synced>());

      final queued = (await store.pending(home)).single;
      expect(queued.id, id(49));
      expect(queued.data['product_id'], id(10));
    },
  );

  test(
    'reduced and rejected results are published and leave the queue',
    () async {
      await engine.syncHousehold(home);
      // Another device eats two yogurts and the rice.
      server.applyFromElsewhere([consume(50, 20, 2), consume(51, 21, 1)]);
      await store.enqueue(home, consume(52, 20, 3));
      await store.enqueue(
        home,
        op(53, 'item.open', {
          'item_id': id(21),
          'new_item_id': id(25),
          'opened_on': '2026-12-07',
        }),
      );
      expect(shownItem(await shown(), 25), isNotNull);
      final published = <List<OperationOutcome>>[];
      final subscription = engine.outcomes.listen(published.add);

      expect(await engine.syncHousehold(home), isA<Synced>());
      await pumpEventQueue();
      await subscription.cancel();

      expect(published, hasLength(1));
      expect(
        [for (final o in published.single) (o.operationId, o.status, o.reason)],
        [
          (id(52), OperationStatus.reduced, 'insufficient_count'),
          (id(53), OperationStatus.rejected, 'item_closed'),
        ],
      );
      expect(await store.pending(home), isEmpty);
      final state = await shown();
      expect(shownItem(state, 25), isNull);
      expect(shownItem(state, 20)!.closed, isTrue);
    },
  );

  test('an outcome says its operation and the shape of the pieces', () async {
    await engine.syncHousehold(home);
    // Another device splits the yogurts into pieces.
    server.applyFromElsewhere([
      op(54, 'item.split', {
        'item_id': id(20),
        'new_item_id': id(26),
        'units_per_package': 2,
      }),
    ]);
    await engine.syncHousehold(home);
    await store.enqueue(home, consume(55, 20, 9));
    await store.enqueue(home, consume(56, 21, 9));
    final published = <List<OperationOutcome>>[];
    final subscription = engine.outcomes.listen(published.add);

    expect(await engine.syncHousehold(home), isA<Synced>());
    await pumpEventQueue();
    await subscription.cancel();

    final byOperation = {for (final o in published.single) o.operationId: o};
    expect(byOperation[id(55)]!.operationType, 'item.consume');
    expect(byOperation[id(55)]!.pieceShape, 'generic');
    // Item 21 still counts packages.
    expect(byOperation[id(56)]!.operationType, 'item.consume');
    expect(byOperation[id(56)]!.pieceShape, isNull);
  });

  test('outcomes can be listened to by more than one listener', () async {
    final first = engine.outcomes.listen((_) {});
    final second = engine.outcomes.listen((_) {});
    await first.cancel();
    await second.cancel();
  });

  group('failures', () {
    late Map<String, Object?> stateBefore;
    late int? cursorBefore;

    setUp(() async {
      await engine.syncHousehold(home);
      await store.enqueue(home, consume(60, 20, 1));
      stateBefore = (await store.serverState(home)).toJson();
      cursorBefore = await store.cursor(home);
    });

    Future<void> expectUnchanged() async {
      expect((await store.pending(home)).map((o) => o.id), [id(60)]);
      expect((await store.serverState(home)).toJson(), stateBefore);
      expect(await store.cursor(home), cursorBefore);
    }

    test('401 signs out and keeps the queue', () async {
      server.failNext = const UnauthenticatedFailure();

      expect(await engine.syncHousehold(home), isA<SyncSignedOut>());
      await expectUnchanged();
    });

    test('404 removes the household and its queue', () async {
      server.failNext = const NotFoundFailure();

      final result = await engine.syncHousehold(home);
      expect(result, isA<SyncHouseholdGone>());
      result as SyncHouseholdGone;
      expect(result.householdId, home);
      expect(result.householdName, 'Home');
      expect(await store.watchHouseholds().first, isEmpty);
      expect(await store.pending(home), isEmpty);
      expect(await store.cursor(home), isNull);
      expect((await store.serverState(home)).toJson(), SyncState().toJson());
    });

    for (final (name, error) in [
      ('a state error', StateError('broken')),
      ('a format error', const FormatException('broken')),
    ]) {
      test('$name is offline, logged, and changes nothing', () async {
        server.failOnRequest(1, error);

        expect(await engine.syncHousehold(home), isA<SyncOffline>());
        expect(logged.single.$2, same(error));
        await expectUnchanged();
      });
    }

    for (final (name, failure) in [
      ('no network', const NetworkFailure()),
      ('429', const RateLimitedFailure(Duration(seconds: 30))),
      ('5xx', const ServerFailure(503, null)),
      ('another 422', const ValidationFailure(null, {})),
    ]) {
      test('$name is offline and changes nothing', () async {
        server.failNext = failure;

        expect(await engine.syncHousehold(home), isA<SyncOffline>());
        await expectUnchanged();
      });
    }
  });
}

/// A server whose every sync request answers `invalid_cursor`.
class _RefusingServer extends FakeSyncServer {
  _RefusingServer(FakeSyncServer like) : super(like.state, cursor: like.cursor);

  @override
  Future<
    ({List<OperationOutcome> results, SyncChangesData changes, int cursor})
  >
  sync(
    String householdId,
    int cursor,
    List<PendingOperation> operations,
  ) async => throw const ValidationFailure('invalid_cursor', {});
}
