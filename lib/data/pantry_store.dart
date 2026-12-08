// Storage of the pantry on the device. The server state of a household is
// written only from the server (replaceServerState for a snapshot,
// applyChanges for changes); what the person does is written only to the
// queue (enqueue).

import 'dart:convert';

import 'package:drift/drift.dart';

import '../sync/rules/state.dart';
import 'account_models.dart';
import 'database.dart';

/// The rows of a `changes` sync response, as app types.
class SyncChangesData {
  SyncChangesData({
    required List<PlaceRow> places,
    required List<ProductRow> products,
    required List<ItemRow> items,
    required List<ProductAliasRow> productAliases,
    required List<String> deletedPlaceIds,
  }) : places = List.unmodifiable(places),
       products = List.unmodifiable(products),
       items = List.unmodifiable(items),
       productAliases = List.unmodifiable(productAliases),
       deletedPlaceIds = List.unmodifiable(deletedPlaceIds);

  /// Places created, updated or restored.
  final List<PlaceRow> places;
  final List<ProductRow> products;

  /// Items created or updated, closed ones included.
  final List<ItemRow> items;
  final List<ProductAliasRow> productAliases;

  /// Ids of the places deleted on the server.
  final List<String> deletedPlaceIds;
}

class PantryStore {
  PantryStore(this._db);

  final AppDatabase _db;

  // Account and ownership.

  /// The id of the person the database belongs to, or null.
  Future<int?> ownerUserId() async {
    final row = await _db.select(_db.account).getSingleOrNull();
    return row?.userId;
  }

  /// Makes the database belong to [userId]. If it belongs to someone else,
  /// or to no one, everything stored is removed first.
  Future<void> claimFor(int userId) => _db.transaction(() async {
    if (await ownerUserId() == userId) return;
    await wipe();
    await _db
        .into(_db.account)
        .insert(AccountCompanion.insert(userId: Value(userId)));
  });

  /// Removes everything stored, preferences included.
  Future<void> wipe() => _db.transaction(() async {
    for (final table in _db.allTables) {
      await _db.delete(table).go();
    }
  });

  /// Stores the account of the owner, and its [settings] if given; settings
  /// already stored are kept otherwise. Throws a [StateError] if the
  /// database belongs to someone else.
  Future<void> saveAccount(AccountInfo account, [AppSettings? settings]) =>
      _db.transaction(() async {
        final owner = await ownerUserId();
        if (owner != null && owner != account.userId) {
          throw StateError(
            'The database belongs to user $owner, not ${account.userId}',
          );
        }
        await _db
            .into(_db.account)
            .insertOnConflictUpdate(
              AccountCompanion.insert(
                userId: Value(account.userId),
                name: Value(account.name),
                email: Value(account.email),
                settingsJson: settings == null
                    ? const Value.absent()
                    : Value(settings.encode()),
              ),
            );
      });

  /// Stores the settings of the owner. Throws a [StateError] if no account
  /// is stored.
  Future<void> saveSettings(AppSettings settings) async {
    final updated = await _db
        .update(_db.account)
        .write(AccountCompanion(settingsJson: Value(settings.encode())));
    if (updated == 0) throw StateError('No account is stored');
  }

  /// The account saved with [saveAccount], or null.
  Future<AccountInfo?> account() async {
    final row = await _db.select(_db.account).getSingleOrNull();
    final name = row?.name;
    final email = row?.email;
    if (row == null || name == null || email == null) return null;
    return AccountInfo(userId: row.userId, name: name, email: email);
  }

  /// The settings saved with [saveAccount], or null; emits on every change.
  Stream<AppSettings?> watchSettings() =>
      _db.select(_db.account).watchSingleOrNull().map((row) {
        final json = row?.settingsJson;
        return json == null ? null : AppSettings.decode(json);
      });

  // Preferences.

  Future<String?> preference(String key) async {
    final row = await (_db.select(
      _db.preferences,
    )..where((p) => p.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  /// Stores [value] under [key]; null removes it.
  Future<void> setPreference(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.preferences)..where((p) => p.key.equals(key))).go();
    } else {
      await _db
          .into(_db.preferences)
          .insertOnConflictUpdate(
            PreferencesCompanion.insert(key: key, value: value),
          );
    }
  }

  // Households.

  /// Stores the households of the person. Households no longer listed are
  /// removed with their state and their queue, and returned as they were
  /// stored. Cursors are kept.
  Future<List<({String id, String name})>> replaceHouseholds(
    List<HouseholdInfo> households,
  ) => _db.transaction(() async {
    final keep = {for (final h in households) h.id};
    final stored = await _db.select(_db.households).get();
    final removed = <({String id, String name})>[];
    for (final h in stored) {
      if (keep.contains(h.id)) continue;
      await removeHousehold(h.id);
      removed.add((id: h.id, name: h.name));
    }
    for (final h in households) {
      await _db
          .into(_db.households)
          .insert(
            HouseholdsCompanion.insert(
              id: h.id,
              name: h.name,
              role: h.role,
              notificationsMuted: h.notificationsMuted,
              memberCount: h.memberCount,
            ),
            onConflict: DoUpdate(
              (_) => HouseholdsCompanion(
                name: Value(h.name),
                role: Value(h.role),
                notificationsMuted: Value(h.notificationsMuted),
                memberCount: Value(h.memberCount),
              ),
            ),
          );
    }
    return removed;
  });

  /// Stores one household, adding it or updating the one with the same id.
  Future<void> upsertHousehold(HouseholdInfo h) => _db
      .into(_db.households)
      .insert(
        HouseholdsCompanion.insert(
          id: h.id,
          name: h.name,
          role: h.role,
          notificationsMuted: h.notificationsMuted,
          memberCount: h.memberCount,
        ),
        onConflict: DoUpdate(
          (_) => HouseholdsCompanion(
            name: Value(h.name),
            role: Value(h.role),
            notificationsMuted: Value(h.notificationsMuted),
            memberCount: Value(h.memberCount),
          ),
        ),
      );

  /// The households, by name; emits on every change.
  Stream<List<HouseholdInfo>> watchHouseholds() =>
      (_db.select(_db.households)..orderBy([
            (h) => OrderingTerm.asc(h.name),
            (h) => OrderingTerm.asc(h.id),
          ]))
          .watch()
          .map(
            (rows) => [
              for (final h in rows)
                HouseholdInfo(
                  id: h.id,
                  name: h.name,
                  role: h.role,
                  notificationsMuted: h.notificationsMuted,
                  memberCount: h.memberCount,
                ),
            ],
          );

  /// The time of the last snapshot or changes stored for a household; null
  /// before the first one or for a household not on the device. Emits on
  /// every change.
  Stream<DateTime?> watchLastSyncedAt(String householdId) =>
      (_db.select(
        _db.households,
      )..where((h) => h.id.equals(householdId))).watch().map((rows) {
        final at = rows.firstOrNull?.lastSyncedAt;
        return at == null ? null : DateTime.parse(at);
      }).distinct();

  /// Removes a household with its state and its queue.
  Future<void> removeHousehold(String householdId) => _db.transaction(() async {
    await _deleteServerState(householdId);
    await (_db.delete(
      _db.pendingOperations,
    )..where((o) => o.householdId.equals(householdId))).go();
    await (_db.delete(
      _db.households,
    )..where((h) => h.id.equals(householdId))).go();
  });

  // Server state.

  /// Replaces the server state of a household with a snapshot.
  Future<void> replaceServerState(
    String householdId,
    SyncState state,
    int cursor,
  ) => _db.transaction(() async {
    await _deleteServerState(householdId);
    await _upsertRows(
      householdId,
      places: state.places,
      deletedPlaces: state.deletedPlaces,
      products: state.products,
      items: state.items,
      productAliases: state.productAliases,
    );
    await _saveCursor(householdId, cursor);
  });

  /// Applies the changes of the server since the last cursor.
  Future<void> applyChanges(
    String householdId,
    SyncChangesData changes,
    int cursor,
  ) => _db.transaction(() async {
    await _upsertRows(
      householdId,
      places: changes.places,
      deletedPlaces: const [],
      products: changes.products,
      items: changes.items,
      productAliases: changes.productAliases,
    );
    if (changes.deletedPlaceIds.isNotEmpty) {
      await (_db.update(_db.places)..where(
            (p) =>
                p.householdId.equals(householdId) &
                p.id.isIn(changes.deletedPlaceIds),
          ))
          .write(const PlacesCompanion(deleted: Value(true)));
    }
    await _saveCursor(householdId, cursor);
  });

  /// The server state of a household as stored. Places are ordered by
  /// position, items by creation, products and aliases by id. The applied
  /// and other household ids are empty: the device does not know them.
  Future<SyncState> serverState(
    String householdId,
  ) => _db.transaction(() async {
    final places =
        await (_db.select(_db.places)
              ..where((p) => p.householdId.equals(householdId))
              ..orderBy([
                (p) => OrderingTerm.asc(p.position),
                (p) => OrderingTerm.asc(p.id),
              ]))
            .get();
    final products =
        await (_db.select(_db.products)
              ..where((p) => p.householdId.equals(householdId))
              ..orderBy([(p) => OrderingTerm.asc(p.id)]))
            .get();
    final items =
        await (_db.select(_db.items)
              ..where((i) => i.householdId.equals(householdId))
              ..orderBy([
                (i) => OrderingTerm.asc(i.createdAt),
                (i) => OrderingTerm.asc(i.id),
              ]))
            .get();
    final aliases =
        await (_db.select(_db.productAliases)
              ..where((a) => a.householdId.equals(householdId))
              ..orderBy([(a) => OrderingTerm.asc(a.oldProductId)]))
            .get();

    PlaceRow place(PlaceRecord p) =>
        PlaceRow(id: p.id, name: p.name, type: p.type, position: p.position);

    return SyncState(
      places: [
        for (final p in places)
          if (!p.deleted) place(p),
      ],
      deletedPlaces: [
        for (final p in places)
          if (p.deleted) place(p),
      ],
      products: [
        for (final p in products)
          ProductRow(
            id: p.id,
            barcode: p.barcode,
            name: p.name,
            brand: p.brand,
            packageDescription: p.packageDescription,
            shape: p.shape,
            resolvedShape: p.resolvedShape,
            typicalShelfLifeDays: p.typicalShelfLifeDays,
            openedShelfLifeDays: p.openedShelfLifeDays,
            unitsPerPackage: p.unitsPerPackage,
          ),
      ],
      items: [
        for (final i in items)
          ItemRow(
            id: i.id,
            productId: i.productId,
            placeId: i.placeId,
            count: i.itemCount,
            expiryDate: i.expiryDate,
            expiryMonthOnly: i.expiryMonthOnly,
            openedOn: i.openedOn,
            openedShelfLifeDays: i.openedShelfLifeDays,
            closed: i.closed,
            createdAt: i.createdAt,
            countsPieces: i.countsPieces,
          ),
      ],
      productAliases: [
        for (final a in aliases)
          ProductAliasRow(oldProductId: a.oldProductId, productId: a.productId),
      ],
    );
  });

  /// The sync cursor of a household; null before its first snapshot.
  Future<int?> cursor(String householdId) async {
    final row = await (_db.select(
      _db.households,
    )..where((h) => h.id.equals(householdId))).getSingleOrNull();
    return row?.cursor;
  }

  /// The server state and the whole queue of a household, read together in
  /// one transaction.
  Future<({SyncState server, List<PendingOperation> queue})> stateAndQueue(
    String householdId,
  ) => _db.transaction(
    () async => (
      server: await serverState(householdId),
      queue: await pending(householdId, limit: null),
    ),
  );

  /// Stores one sync step in one transaction: drops the operations the
  /// server answered, applies [changes] or replaces the state with
  /// [snapshot] (at most one of them), saves [cursor] and rewrites the
  /// queue with [aliases]. Watchers see the state before or after the
  /// step, never in between.
  Future<void> commitSync(
    String householdId, {
    required Iterable<String> droppedOperationIds,
    SyncChangesData? changes,
    SyncState? snapshot,
    required int cursor,
    List<ProductAliasRow> aliases = const [],
  }) {
    if (changes != null && snapshot != null) {
      throw ArgumentError('Give changes or a snapshot, not both');
    }
    return _db.transaction(() async {
      await dropPending(droppedOperationIds);
      if (snapshot != null) {
        await replaceServerState(householdId, snapshot, cursor);
      } else if (changes != null) {
        await applyChanges(householdId, changes, cursor);
      } else {
        await _saveCursor(householdId, cursor);
      }
      await remapPending(householdId, aliases);
    });
  }

  /// The server state and the whole queue of [householdId], as
  /// [stateAndQueue]: once on listen, then whenever either of them
  /// changes. A change of another household is read but not emitted.
  Stream<({SyncState server, List<PendingOperation> queue})> watchChanges(
    String householdId,
  ) => _watchPantryTables()
      .asyncMap((_) => stateAndQueue(householdId))
      .distinct((a, b) => _stateAndQueueJson(a) == _stateAndQueueJson(b));

  static String _stateAndQueueJson(
    ({SyncState server, List<PendingOperation> queue}) value,
  ) => jsonEncode([
    value.server.toJson(),
    for (final op in value.queue) op.toJson(),
  ]);

  /// Emits when the server state or the queue of any household changes,
  /// and once on listen.
  Stream<void> _watchPantryTables() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.places,
          _db.products,
          _db.productAliases,
          _db.items,
          _db.pendingOperations,
        },
      )
      .watch()
      .map((_) {});

  // Queue.

  /// Appends an operation made on the device to the queue of a household.
  Future<void> enqueue(String householdId, PendingOperation op) =>
      enqueueAll(householdId, [op]);

  /// Appends the operations of one gesture to the queue of a household, in
  /// order, in one transaction: if one cannot be stored, none is.
  Future<void> enqueueAll(String householdId, List<PendingOperation> ops) =>
      _db.transaction(() async {
        for (final op in ops) {
          await _db
              .into(_db.pendingOperations)
              .insert(
                PendingOperationsCompanion.insert(
                  id: op.id,
                  householdId: householdId,
                  type: op.type,
                  occurredAt: op.occurredAt,
                  dataJson: jsonEncode(op.data),
                ),
              );
        }
      });

  /// The first [limit] operations of the queue of a household, in the order
  /// they were made; all of them when [limit] is null.
  Future<List<PendingOperation>> pending(
    String householdId, {
    int? limit = 500,
  }) async {
    final query = _db.select(_db.pendingOperations)
      ..where((o) => o.householdId.equals(householdId))
      ..orderBy([(o) => OrderingTerm.asc(o.seq)]);
    if (limit != null) query.limit(limit);
    return [for (final row in await query.get()) _operation(row)];
  }

  /// Removes the operations with the given ids from the queue.
  Future<void> dropPending(Iterable<String> operationIds) async {
    final ids = operationIds.toList();
    if (ids.isEmpty) return;
    await (_db.delete(
      _db.pendingOperations,
    )..where((o) => o.id.isIn(ids))).go();
  }

  /// Rewrites `product_id` in the queued operations of a household from the
  /// old id of each alias to the product it was merged into.
  Future<void> remapPending(
    String householdId,
    List<ProductAliasRow> aliases,
  ) => _db.transaction(() async {
    final target = {for (final a in aliases) a.oldProductId: a.productId};
    if (target.isEmpty) return;
    final rows = await (_db.select(
      _db.pendingOperations,
    )..where((o) => o.householdId.equals(householdId))).get();
    for (final row in rows) {
      final data = Map<String, Object?>.from(jsonDecode(row.dataJson) as Map);
      final productId = data['product_id'];
      final next = target[productId];
      if (next == null) continue;
      data['product_id'] = next;
      await (_db.update(_db.pendingOperations)
            ..where((o) => o.seq.equals(row.seq)))
          .write(PendingOperationsCompanion(dataJson: Value(jsonEncode(data))));
    }
  });

  PendingOperation _operation(PendingOperationRecord row) => PendingOperation(
    id: row.id,
    type: row.type,
    occurredAt: row.occurredAt,
    data: Map<String, Object?>.from(jsonDecode(row.dataJson) as Map),
  );

  Future<void> _deleteServerState(String householdId) async {
    await (_db.delete(
      _db.places,
    )..where((r) => r.householdId.equals(householdId))).go();
    await (_db.delete(
      _db.products,
    )..where((r) => r.householdId.equals(householdId))).go();
    await (_db.delete(
      _db.productAliases,
    )..where((r) => r.householdId.equals(householdId))).go();
    await (_db.delete(
      _db.items,
    )..where((r) => r.householdId.equals(householdId))).go();
  }

  Future<void> _upsertRows(
    String householdId, {
    required List<PlaceRow> places,
    required List<PlaceRow> deletedPlaces,
    required List<ProductRow> products,
    required List<ItemRow> items,
    required List<ProductAliasRow> productAliases,
  }) => _db.batch((batch) {
    PlacesCompanion place(PlaceRow p, {required bool deleted}) =>
        PlacesCompanion.insert(
          householdId: householdId,
          id: p.id,
          name: p.name,
          type: p.type,
          position: p.position,
          deleted: Value(deleted),
        );
    batch.insertAllOnConflictUpdate(_db.places, [
      for (final p in places) place(p, deleted: false),
      for (final p in deletedPlaces) place(p, deleted: true),
    ]);
    batch.insertAllOnConflictUpdate(_db.products, [
      for (final p in products)
        ProductsCompanion.insert(
          householdId: householdId,
          id: p.id,
          barcode: Value(p.barcode),
          name: Value(p.name),
          brand: Value(p.brand),
          packageDescription: Value(p.packageDescription),
          shape: Value(p.shape),
          resolvedShape: p.resolvedShape,
          typicalShelfLifeDays: Value(p.typicalShelfLifeDays),
          openedShelfLifeDays: Value(p.openedShelfLifeDays),
          unitsPerPackage: Value(p.unitsPerPackage),
        ),
    ]);
    batch.insertAllOnConflictUpdate(_db.items, [
      for (final i in items)
        ItemsCompanion.insert(
          householdId: householdId,
          id: i.id,
          productId: i.productId,
          placeId: i.placeId,
          itemCount: i.count,
          expiryDate: Value(i.expiryDate),
          expiryMonthOnly: i.expiryMonthOnly,
          openedOn: Value(i.openedOn),
          openedShelfLifeDays: Value(i.openedShelfLifeDays),
          closed: i.closed,
          createdAt: i.createdAt,
          countsPieces: Value(i.countsPieces),
        ),
    ]);
    batch.insertAllOnConflictUpdate(_db.productAliases, [
      for (final a in productAliases)
        ProductAliasesCompanion.insert(
          householdId: householdId,
          oldProductId: a.oldProductId,
          productId: a.productId,
        ),
    ]);
  });

  Future<void> _saveCursor(String householdId, int cursor) async {
    final updated =
        await (_db.update(
          _db.households,
        )..where((h) => h.id.equals(householdId))).write(
          HouseholdsCompanion(
            cursor: Value(cursor),
            lastSyncedAt: Value(DateTime.now().toUtc().toIso8601String()),
          ),
        );
    if (updated == 0) {
      throw StateError('Unknown household $householdId');
    }
  }
}
