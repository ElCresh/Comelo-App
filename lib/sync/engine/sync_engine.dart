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

class SyncEngine {
  SyncEngine({required PantryStore store, required SyncApi api})
    : _store = store,
      _api = api;

  /// The most operations the contract accepts in one request.
  static const batchSize = 500;

  final PantryStore _store;
  final SyncApi _api;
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
      developer.log(
        'Sync of $householdId refused',
        name: 'comelo.sync',
        error: e,
        stackTrace: stack,
      );
      return const SyncOffline();
    }
  }

  Future<void> _loadSnapshot(String householdId) async {
    final snapshot = await _api.snapshot(householdId);
    await _store.commitSync(
      householdId,
      droppedOperationIds: const [],
      snapshot: snapshot.state,
      cursor: snapshot.cursor,
    );
  }

  Future<void> _sendQueue(String householdId) async {
    while (true) {
      final known = (await _store.serverState(householdId)).productAliases;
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
      if (notable.isNotEmpty) _outcomes.add(List.unmodifiable(notable));

      // A full request may have left more of the queue behind; a request
      // that dropped nothing would send the same operations again.
      if (batch.length < batchSize || response.results.isEmpty) return;
    }
  }
}
