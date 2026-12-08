// Sends the queue of a household to the server and stores what comes back.
// Every step (a snapshot, or one answered request) is stored with one
// PantryStore.commitSync, so the shown state never mixes two steps.

import 'dart:async';
import 'dart:developer' as developer;

import '../../api/api_error.dart';
import '../../data/pantry_store.dart';
import '../rules/state.dart';
import 'sync_api.dart';

/// How a sync of one household ended.
sealed class HouseholdSyncResult {
  const HouseholdSyncResult();
}

/// The queue was sent and the state is the server's as of [at].
final class Synced extends HouseholdSyncResult {
  const Synced(this.at);

  final DateTime at;
}

/// The server could not be reached, refused for now (429) or failed (5xx).
/// Queue and state are unchanged.
final class SyncOffline extends HouseholdSyncResult {
  const SyncOffline();
}

/// The server answered 401; the queue is kept.
final class SyncSignedOut extends HouseholdSyncResult {
  const SyncSignedOut();
}

/// The household no longer exists or the person is no longer a member; it
/// was removed from the device with its queue.
final class SyncHouseholdGone extends HouseholdSyncResult {
  const SyncHouseholdGone(this.householdId, this.householdName);

  final String householdId;

  /// The name the household had on the device; null if it was unknown.
  final String? householdName;
}

/// Writes a sync problem to the log of the app; replaced in tests.
typedef SyncLog = void Function(String message, Object error, StackTrace stack);

void _developerLog(String message, Object error, StackTrace stack) => developer
    .log(message, name: 'comelo.sync', error: error, stackTrace: stack);

class SyncEngine {
  SyncEngine({
    required PantryStore store,
    required SyncApi api,
    SyncLog log = _developerLog,
  }) : _store = store,
       _api = api,
       _log = log;

  /// The most operations the contract accepts in one request.
  static const batchSize = 500;

  final PantryStore _store;
  final SyncApi _api;
  final SyncLog _log;
  final _outcomes = StreamController<List<OperationOutcome>>.broadcast();

  /// The `reduced` and `rejected` results of each answered request.
  Stream<List<OperationOutcome>> get outcomes => _outcomes.stream;

  /// Loads the snapshot if the household has no cursor, then sends the
  /// queue in requests of [batchSize] operations until it is sent.
  Future<HouseholdSyncResult> syncHousehold(String householdId) async {
    try {
      try {
        if (await _store.cursor(householdId) == null) {
          await _loadSnapshot(householdId);
        }
        await _sendQueue(householdId);
      } on ValidationFailure catch (e) {
        if (e.code != 'invalid_cursor') rethrow;
        await _loadSnapshot(householdId);
        await _sendQueue(householdId);
      }
      return Synced(DateTime.now().toUtc());
    } on UnauthenticatedFailure {
      return const SyncSignedOut();
    } on NotFoundFailure {
      final households = await _store.watchHouseholds().first;
      final name = households
          .where((h) => h.id == householdId)
          .firstOrNull
          ?.name;
      await _store.removeHousehold(householdId);
      return SyncHouseholdGone(householdId, name);
    } on NetworkFailure {
      return const SyncOffline();
    } on RateLimitedFailure {
      return const SyncOffline();
    } on ServerFailure {
      return const SyncOffline();
    } on ValidationFailure catch (e, stack) {
      // Only a wrong envelope or a cursor refused right after a snapshot
      // get here; the queue is kept for the next attempt.
      _log('Sync of $householdId refused', e, stack);
      return const SyncOffline();
    } on _Unanswered catch (e, stack) {
      _log('Sync of $householdId left operations unanswered', e, stack);
      return const SyncOffline();
    } catch (e, stack) {
      // A response that cannot be read, or the database failing: the step
      // was not stored and the queue is kept for the next attempt.
      _log('Sync of $householdId failed', e, stack);
      return const SyncOffline();
    }
  }

  /// Closes [outcomes]; the engine is not used after.
  Future<void> dispose() => _outcomes.close();

  Future<void> _loadSnapshot(String householdId) async {
    final snapshot = await _api.snapshot(householdId);
    await _store.commitSync(
      householdId,
      droppedOperationIds: const [],
      snapshot: snapshot.state,
      cursor: snapshot.cursor,
    );
  }

  /// [results] with the type of their operation and, when it was on items
  /// that count pieces, the shape of the product, so the notice can name
  /// the pieces. [before] is the server state the batch was made from: the
  /// items are those the person acted on, not what the answer changed.
  List<OperationOutcome> _described(
    SyncState before,
    List<OperationOutcome> results,
    List<PendingOperation> batch,
  ) {
    final sent = {for (final op in batch) op.id: op};
    final items = {for (final i in before.items) i.id: i};
    final products = {for (final p in before.products) p.id: p};
    return [
      for (final result in results)
        result.describedBy(
          operationType: sent[result.operationId]?.type,
          pieceShape: _pieceShape(
            items[sent[result.operationId]?.data['item_id']],
            products,
          ),
        ),
    ];
  }

  static String? _pieceShape(ItemRow? item, Map<String, ProductRow> products) =>
      item != null && item.countsPieces
      ? products[item.productId]?.resolvedShape
      : null;

  Future<void> _sendQueue(String householdId) async {
    while (true) {
      final before = await _store.serverState(householdId);
      final known = before.productAliases;
      await _store.remapPending(householdId, known);
      final batch = await _store.pending(householdId, limit: batchSize);
      final cursor = await _store.cursor(householdId);
      if (cursor == null) {
        throw StateError('Household $householdId has no cursor');
      }

      final response = await _api.sync(householdId, cursor, batch);

      await _store.commitSync(
        householdId,
        droppedOperationIds: [
          for (final result in response.results) result.operationId,
        ],
        changes: response.changes,
        cursor: response.cursor,
        aliases: [...known, ...response.changes.productAliases],
      );
      final notable = [
        for (final result in response.results)
          if (result.status == OperationStatus.reduced ||
              result.status == OperationStatus.rejected)
            result,
      ];
      if (notable.isNotEmpty && !_outcomes.isClosed) {
        _outcomes.add(List.unmodifiable(_described(before, notable, batch)));
      }

      // Operations sent without a result stay queued: the queue is not
      // sent, and sending them again would answer the same.
      final answered = {for (final r in response.results) r.operationId};
      final unanswered = batch.where((op) => !answered.contains(op.id));
      if (unanswered.isNotEmpty) throw _Unanswered(unanswered.length);

      // A full request may have left more of the queue behind.
      if (batch.length < batchSize) return;
    }
  }
}

/// The server answered a sync request without the result of some of the
/// operations sent.
class _Unanswered implements Exception {
  const _Unanswered(this.count);

  final int count;

  @override
  String toString() => '$count operations sent had no result';
}
