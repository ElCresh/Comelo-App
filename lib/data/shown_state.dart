// What the app shows: the server state with the operations still in the
// queue applied by the same rules as the server.

import '../sync/rules/apply_batch.dart';
import '../sync/rules/state.dart';
import 'pantry_store.dart';

/// The server state with [queue] applied in order. Operations the server
/// would reject leave the state as it is. [now] is a UTC ISO 8601 time,
/// used as `created_at` of the items the queue creates.
SyncState shownState(
  SyncState server,
  List<PendingOperation> queue, {
  required String now,
}) {
  final base = SyncState(
    places: server.places,
    deletedPlaces: server.deletedPlaces,
    products: server.products,
    items: server.items,
    productAliases: server.productAliases,
  );
  return applyBatch(base, [
    for (final op in queue) op.toJson(),
  ], now: now).state;
}

/// The shown state of a household, computed again whenever the server state
/// or the queue changes.
Stream<SyncState> watchShownState(
  PantryStore store,
  String householdId, {
  DateTime Function() clock = DateTime.now,
}) => store.watchChanges().asyncMap((_) async {
  final server = await store.serverState(householdId);
  final queue = await store.pending(householdId, limit: null);
  return shownState(server, queue, now: clock().toUtc().toIso8601String());
});
