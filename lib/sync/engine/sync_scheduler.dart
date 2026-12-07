// When households are synced: at start, on return to the foreground, on a
// pull, shortly after a change, and every [period] while in the foreground.
// A household is never synced twice at once.

import 'dart:async';
import 'dart:developer' as developer;

import 'sync_engine.dart';

class SyncScheduler {
  SyncScheduler({
    required SyncEngine engine,
    required Future<List<String>> Function() households,
    required void Function(String householdId, HouseholdSyncResult result)
    onResult,
    Duration debounce = const Duration(seconds: 2),
    Duration period = const Duration(seconds: 30),
  }) : _engine = engine,
       _households = households,
       _onResult = onResult,
       _debounce = debounce,
       _period = period;

  final SyncEngine _engine;
  final Future<List<String>> Function() _households;
  final void Function(String householdId, HouseholdSyncResult result) _onResult;
  final Duration _debounce;
  final Duration _period;

  Timer? _periodic;
  final Map<String, Timer> _soon = {};

  /// The sync running for each household.
  final Map<String, Future<void>> _running = {};

  /// The one sync waiting for the running one, for each household.
  final Map<String, Future<void>> _next = {};

  /// Changes with [discardRunning].
  int _round = 0;

  /// Syncs every household; completes when all of them are done.
  Future<void> syncAll() async {
    final List<String> ids;
    try {
      ids = await _households();
    } catch (e, stack) {
      _log('Households could not be read', e, stack);
      return;
    }
    await Future.wait([for (final id in ids) _sync(id)]);
  }

  /// Syncs [householdId] [_debounce] after the last of a series of calls.
  void requestSoon(String householdId) {
    _soon.remove(householdId)?.cancel();
    _soon[householdId] = Timer(_debounce, () {
      _soon.remove(householdId);
      _sync(householdId);
    });
  }

  /// Syncs every household every [_period] until [stop].
  void start() {
    _periodic ??= Timer.periodic(_period, (_) => syncAll());
  }

  /// Stops the periodic syncs and drops the requests not started yet.
  void stop() {
    _periodic?.cancel();
    _periodic = null;
    for (final timer in _soon.values) {
      timer.cancel();
    }
    _soon.clear();
  }

  /// The syncs running now end without a result: they were started for a
  /// session that is over (signed out, or the token was refused), and a
  /// late 401 must not end the session that follows.
  void discardRunning() => _round++;

  Future<void> _sync(String householdId) {
    final next = _next[householdId];
    if (next != null) return next;
    final running = _running[householdId];
    if (running == null) return _start(householdId);
    final queued = running.then((_) {
      _next.remove(householdId);
      return _start(householdId);
    });
    _next[householdId] = queued;
    return queued;
  }

  Future<void> _start(String householdId) {
    final run = _runOnce(householdId);
    _running[householdId] = run;
    return run.whenComplete(() {
      if (identical(_running[householdId], run)) {
        _running.remove(householdId);
      }
    });
  }

  Future<void> _runOnce(String householdId) async {
    final round = _round;
    try {
      final result = await _engine.syncHousehold(householdId);
      if (round != _round) return;
      _onResult(householdId, result);
    } catch (e, stack) {
      _log('Sync of $householdId failed', e, stack);
    }
  }

  void _log(String message, Object error, StackTrace stack) => developer.log(
    message,
    name: 'comelo.sync',
    error: error,
    stackTrace: stack,
  );
}
