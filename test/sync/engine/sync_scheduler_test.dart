import 'dart:async';

import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/engine/sync_scheduler.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

/// An engine that records the syncs it starts; each one ends when the test
/// completes it, or at once when [instant].
class _FakeEngine implements SyncEngine {
  _FakeEngine({this.instant = true});

  final bool instant;
  final List<String> started = [];
  final List<Completer<HouseholdSyncResult>> running = [];
  int active = 0;
  int mostActive = 0;

  @override
  Stream<List<OperationOutcome>> get outcomes => const Stream.empty();

  @override
  Future<HouseholdSyncResult> syncHousehold(String householdId) async {
    started.add(householdId);
    active++;
    if (active > mostActive) mostActive = active;
    try {
      if (instant) return Synced(DateTime.utc(2026, 12, 7));
      final done = Completer<HouseholdSyncResult>();
      running.add(done);
      return await done.future;
    } finally {
      active--;
    }
  }

  void finishAll() {
    for (final done in running) {
      if (!done.isCompleted) done.complete(const SyncOffline());
    }
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  late _FakeEngine engine;
  late List<HouseholdSyncResult> results;
  late List<String> resultHouseholds;

  SyncScheduler scheduler({List<String> households = const ['home']}) =>
      SyncScheduler(
        engine: engine,
        households: () async => households,
        onResult: (householdId, result) {
          resultHouseholds.add(householdId);
          results.add(result);
        },
      );

  setUp(() {
    engine = _FakeEngine();
    results = [];
    resultHouseholds = [];
  });

  test('each result comes with its household', () {
    fakeAsync((async) {
      scheduler(households: ['home', 'seaside']).syncAll();
      async.flushMicrotasks();

      expect(resultHouseholds, ['home', 'seaside']);
      expect(results, hasLength(2));
    });
  });

  test('the syncs running when discarded end without a result', () {
    fakeAsync((async) {
      engine = _FakeEngine(instant: false);
      final s = scheduler(households: ['home']);
      s.syncAll();
      async.flushMicrotasks();

      s.discardRunning();
      engine.finishAll();
      async.flushMicrotasks();
      expect(results, isEmpty);

      // A sync started after is told as usual.
      s.syncAll();
      async.flushMicrotasks();
      engine.finishAll();
      async.flushMicrotasks();
      expect(results.single, isA<SyncOffline>());
    });
  });

  test('three requests within a second give one sync 2 s after the last', () {
    fakeAsync((async) {
      final s = scheduler();
      s.requestSoon('home');
      async.elapse(const Duration(milliseconds: 500));
      s.requestSoon('home');
      async.elapse(const Duration(milliseconds: 500));
      s.requestSoon('home');

      async.elapse(const Duration(milliseconds: 1999));
      expect(engine.started, isEmpty);

      async.elapse(const Duration(milliseconds: 1));
      expect(engine.started, ['home']);
      expect(results.single, isA<Synced>());

      async.elapse(const Duration(seconds: 10));
      expect(engine.started, ['home']);
    });
  });

  test('requests for two households are debounced separately', () {
    fakeAsync((async) {
      final s = scheduler();
      s.requestSoon('home');
      s.requestSoon('beach');

      async.elapse(const Duration(seconds: 2));
      expect(engine.started, unorderedEquals(['home', 'beach']));
    });
  });

  test('after start every household syncs every 30 s until stop', () {
    fakeAsync((async) {
      final s = scheduler(households: ['home', 'beach']);
      s.start();

      async.elapse(const Duration(seconds: 29));
      expect(engine.started, isEmpty);

      async.elapse(const Duration(seconds: 1));
      expect(engine.started, ['home', 'beach']);

      async.elapse(const Duration(seconds: 30));
      expect(engine.started, hasLength(4));

      s.stop();
      async.elapse(const Duration(minutes: 5));
      expect(engine.started, hasLength(4));
    });
  });

  test('start twice keeps one timer', () {
    fakeAsync((async) {
      final s = scheduler();
      s.start();
      s.start();

      async.elapse(const Duration(seconds: 30));
      expect(engine.started, ['home']);
      s.stop();
    });
  });

  test('stop cancels a pending request', () {
    fakeAsync((async) {
      final s = scheduler();
      s.requestSoon('home');
      s.stop();

      async.elapse(const Duration(seconds: 5));
      expect(engine.started, isEmpty);
    });
  });

  test('syncAll during a sync of the same household gives one more, after', () {
    fakeAsync((async) {
      engine = _FakeEngine(instant: false);
      final s = scheduler();
      var allDone = 0;

      s.syncAll().then((_) => allDone++);
      async.flushMicrotasks();
      expect(engine.started, ['home']);

      s.syncAll().then((_) => allDone++);
      s.syncAll().then((_) => allDone++);
      s.requestSoon('home');
      async.elapse(const Duration(seconds: 3));
      expect(engine.started, ['home']);
      expect(allDone, 0);

      engine.finishAll();
      async.flushMicrotasks();
      expect(engine.started, ['home', 'home']);
      expect(engine.mostActive, 1);
      expect(allDone, 1);

      engine.finishAll();
      async.flushMicrotasks();
      expect(engine.started, ['home', 'home']);
      expect(allDone, 3);
      expect(results, hasLength(2));
    });
  });

  test('an error of the engine does not stop the next syncs', () {
    fakeAsync((async) {
      final failing = _ThrowingEngine();
      final s = SyncScheduler(
        engine: failing,
        households: () async => ['home'],
        onResult: (_, result) => results.add(result),
      );

      s.syncAll();
      async.flushMicrotasks();
      s.syncAll();
      async.flushMicrotasks();

      expect(failing.calls, 2);
      expect(results, isEmpty);
    });
  });
}

class _ThrowingEngine implements SyncEngine {
  int calls = 0;

  @override
  Stream<List<OperationOutcome>> get outcomes => const Stream.empty();

  @override
  Future<HouseholdSyncResult> syncHousehold(String householdId) async {
    calls++;
    throw StateError('database closed');
  }

  @override
  Future<void> dispose() async {}
}
