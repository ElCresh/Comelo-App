// A sync server in memory: it applies operations with the same rules as the
// real server (applyBatch) and answers with the rows changed after the
// cursor of the request.

import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/sync/engine/sync_api.dart';
import 'package:comelo/sync/rules/apply_batch.dart';
import 'package:comelo/sync/rules/state.dart';

class FakeSyncServer implements SyncApi {
  FakeSyncServer(SyncState initial, {int cursor = 1}) {
    resetTo(initial, cursor: cursor);
  }

  /// The state at every cursor the server has given out.
  final Map<int, SyncState> _history = {};
  int _cursor = 0;
  int _clock = 0;

  /// The operations of every sync request, as received, in order.
  final List<List<PendingOperation>> requests = [];

  /// The results of every sync request, answered or not, in order.
  final List<List<OperationOutcome>> results = [];

  /// The number of snapshot requests.
  int snapshots = 0;

  /// Thrown by the next call, before anything is applied.
  ApiFailure? failNext;

  /// Thrown by the next sync request after its operations are applied, as
  /// when the response is lost.
  ApiFailure? failAfterApply;

  /// Called by the next sync request after it is received and before it is
  /// answered.
  Future<void> Function()? duringNextRequest;

  /// The next sync request applies its operations but answers without
  /// their results, as a faulty server would.
  bool dropNextResults = false;

  /// Thrown instead of answering by the sync requests, counted from 1 from
  /// now, given to [failOnRequest].
  final Map<int, Object> _failOn = {};
  int _received = 0;

  /// The [n]-th sync request from now (1 is the next one) throws [error]
  /// before anything is applied: a cycle of several requests stops midway.
  void failOnRequest(int n, Object error) => _failOn[_received + n] = error;

  SyncState get state => _history[_cursor]!;
  int get cursor => _cursor;

  /// Replaces the state and the history, as a server restored from a backup.
  void resetTo(SyncState state, {required int cursor}) {
    _history
      ..clear()
      ..[cursor] = state;
    _cursor = cursor;
  }

  /// Applies [operations] as if another device had sent them.
  List<OperationOutcome> applyFromElsewhere(List<PendingOperation> operations) {
    final out = applyBatch(state, [
      for (final op in operations) op.toJson(),
    ], now: _now());
    _advance(out.state);
    return out.results;
  }

  @override
  Future<({SyncState state, int cursor})> snapshot(String householdId) async {
    _throwIfProgrammed();
    snapshots++;
    final current = state;
    return (
      state: SyncState(
        places: current.places,
        products: current.products,
        items: [
          for (final i in current.items)
            if (!i.closed) i,
        ],
        productAliases: current.productAliases,
      ),
      cursor: _cursor,
    );
  }

  @override
  Future<
    ({List<OperationOutcome> results, SyncChangesData changes, int cursor})
  >
  sync(
    String householdId,
    int cursor,
    List<PendingOperation> operations,
  ) async {
    _throwIfProgrammed();
    _received++;
    final error = _failOn.remove(_received);
    if (error != null) throw error;
    if (!_history.containsKey(cursor)) {
      throw const ValidationFailure('invalid_cursor', {
        'cursor': ['The cursor is not valid for this household.'],
      });
    }
    requests.add(List.unmodifiable(operations));
    final out = applyBatch(state, [
      for (final op in operations) op.toJson(),
    ], now: _now());
    _advance(out.state);
    results.add(out.results);

    final during = duringNextRequest;
    duringNextRequest = null;
    if (during != null) await during();

    final lost = failAfterApply;
    if (lost != null) {
      failAfterApply = null;
      throw lost;
    }
    final dropped = dropNextResults;
    dropNextResults = false;
    return (
      results: dropped ? const <OperationOutcome>[] : out.results,
      changes: _changesAfter(cursor),
      cursor: _cursor,
    );
  }

  void _throwIfProgrammed() {
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
  }

  String _now() {
    _clock++;
    return DateTime.utc(2026, 12, 7, 9, 0, _clock).toIso8601String();
  }

  void _advance(SyncState next) {
    _cursor++;
    _history[_cursor] = next;
  }

  SyncChangesData _changesAfter(int cursor) {
    final before = _history[cursor]!;
    final after = state;

    List<T> changed<T>(
      List<T> now,
      List<T> then,
      String Function(T) key,
      Map<String, Object?> Function(T) json,
    ) {
      final old = {for (final row in then) key(row): json(row).toString()};
      return [
        for (final row in now)
          if (old[key(row)] != json(row).toString()) row,
      ];
    }

    final deletedBefore = {for (final p in before.deletedPlaces) p.id};
    return SyncChangesData(
      places: changed(
        after.places,
        before.places,
        (p) => p.id,
        (p) => p.toJson(),
      ),
      products: changed(
        after.products,
        before.products,
        (p) => p.id,
        (p) => p.toJson(),
      ),
      items: changed(after.items, before.items, (i) => i.id, (i) => i.toJson()),
      productAliases: changed(
        after.productAliases,
        before.productAliases,
        (a) => a.oldProductId,
        (a) => a.toJson(),
      ),
      deletedPlaceIds: [
        for (final p in after.deletedPlaces)
          if (!deletedBefore.contains(p.id)) p.id,
      ],
    );
  }
}
