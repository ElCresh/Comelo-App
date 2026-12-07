import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/engine/sync_scheduler.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/sync_status.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
const seaside = 'aaaaaaaa-0000-4000-8000-000000000002';

HouseholdInfo household(String id, String name) => HouseholdInfo(
  id: id,
  name: name,
  role: 'owner',
  notificationsMuted: false,
  memberCount: 1,
);

/// Records the syncs asked for.
class _FakeScheduler implements SyncScheduler {
  int syncAllCalls = 0;

  @override
  Future<void> syncAll() async => syncAllCalls++;

  @override
  void requestSoon(String householdId) {}

  @override
  void start() {}

  @override
  void stop() {}

  @override
  void discardRunning() {}
}

/// Lets the database answer, then the widget draw what it answered.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('syncAge', () {
    late AppLocalizations en;
    late AppLocalizations it;

    setUpAll(() async {
      en = await AppLocalizations.delegate.load(const Locale('en'));
      it = await AppLocalizations.delegate.load(const Locale('it'));
    });

    test('minutes under an hour, at least one', () {
      expect(syncAge(en, Duration.zero), '1 min ago');
      expect(syncAge(en, const Duration(seconds: -30)), '1 min ago');
      expect(syncAge(en, const Duration(minutes: 5, seconds: 59)), '5 min ago');
      expect(syncAge(it, const Duration(minutes: 5)), 'da 5 min');
      expect(syncAge(it, const Duration(minutes: 59)), 'da 59 min');
    });

    test('then hours under a day', () {
      expect(syncAge(en, const Duration(minutes: 60)), '1 hour ago');
      expect(
        syncAge(en, const Duration(hours: 23, minutes: 59)),
        '23 hours ago',
      );
      expect(syncAge(it, const Duration(hours: 1)), 'da 1 ora');
      expect(syncAge(it, const Duration(hours: 3)), 'da 3 ore');
    });

    test('then days', () {
      expect(syncAge(en, const Duration(hours: 24)), '1 day ago');
      expect(syncAge(en, const Duration(days: 12)), '12 days ago');
      expect(syncAge(it, const Duration(days: 1)), 'da 1 giorno');
      expect(syncAge(it, const Duration(days: 4)), 'da 4 giorni');
    });
  });

  group('lastSyncResultsProvider', () {
    test('keeps the last result of each household', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      final results = c.read(lastSyncResultsProvider.notifier);

      results.record(home, const SyncOffline());
      results.record(seaside, Synced(DateTime.utc(2026, 12, 7)));
      expect(c.read(lastSyncResultsProvider)[home], isA<SyncOffline>());
      expect(c.read(lastSyncResultsProvider)[seaside], isA<Synced>());

      results.record(home, Synced(DateTime.utc(2026, 12, 7)));
      expect(c.read(lastSyncResultsProvider)[home], isA<Synced>());

      results.record(home, const SyncHouseholdGone(home, 'Home'));
      expect(c.read(lastSyncResultsProvider).containsKey(home), isFalse);
    });

    test('a household gone told by the session has no result', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c
          .read(lastSyncResultsProvider.notifier)
          .record(home, const SyncOffline());

      c.read(reportSyncResultProvider)(const SyncHouseholdGone(home, 'Home'));

      expect(c.read(lastSyncResultsProvider).containsKey(home), isFalse);
    });
  });

  group('PantryStore.watchLastSyncedAt', () {
    test('emits the time of the last sync stored, null before', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = PantryStore(db);
      await store.replaceHouseholds([household(home, 'Home')]);

      expect(await store.watchLastSyncedAt(home).first, isNull);
      expect(await store.watchLastSyncedAt(seaside).first, isNull);

      await (db.update(db.households)..where((h) => h.id.equals(home))).write(
        const HouseholdsCompanion(
          lastSyncedAt: Value('2026-12-07T09:55:00.000Z'),
        ),
      );
      expect(
        await store.watchLastSyncedAt(home).first,
        DateTime.utc(2026, 12, 7, 9, 55),
      );
    });
  });

  group('SyncStatus', () {
    late AppDatabase db;
    late PantryStore store;
    late _FakeScheduler scheduler;
    final now = DateTime.utc(2026, 12, 7, 10);

    Future<void> start(
      WidgetTester tester, {
      String? lastSyncedAt,
      Locale locale = const Locale('en'),
    }) async {
      await tester.runAsync(() async {
        db = AppDatabase(NativeDatabase.memory());
        store = PantryStore(db);
        await store.replaceHouseholds([household(home, 'Home')]);
        if (lastSyncedAt != null) {
          await (db.update(db.households)..where((h) => h.id.equals(home)))
              .write(HouseholdsCompanion(lastSyncedAt: Value(lastSyncedAt)));
        }
      });
      scheduler = _FakeScheduler();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => now),
            syncSchedulerProvider.overrideWithValue(scheduler),
          ],
          child: MaterialApp(
            theme: comeloTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: locale,
            home: const Scaffold(body: SyncStatus(householdId: home)),
          ),
        ),
      );
      await settle(tester);
    }

    void testStatus(String description, WidgetTesterCallback body) {
      testWidgets(description, (tester) async {
        await body(tester);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(Duration.zero);
        await tester.runAsync(db.close);
      });
    }

    testStatus('tells how long ago the last sync was', (tester) async {
      await start(tester, lastSyncedAt: '2026-12-07T09:55:00.000Z');
      expect(find.text('Not synced · 5 min ago'), findsOneWidget);
    });

    testStatus('in Italian', (tester) async {
      await start(
        tester,
        lastSyncedAt: '2026-12-07T09:55:00.000Z',
        locale: const Locale('it'),
      );
      expect(find.text('Non sincronizzato · da 5 min'), findsOneWidget);
    });

    testStatus('without a sync ever it only says so', (tester) async {
      await start(tester);
      expect(find.text('Not synced'), findsOneWidget);
    });

    testStatus('a tap anywhere on the strip syncs every household', (
      tester,
    ) async {
      await start(tester, lastSyncedAt: '2026-12-07T09:55:00.000Z');
      await tester.tap(find.byType(SyncStatus));
      await tester.pump();
      expect(scheduler.syncAllCalls, 1);

      await tester.tapAt(
        tester.getTopLeft(find.byType(SyncStatus)) + const Offset(4, 4),
      );
      await tester.pump();
      expect(scheduler.syncAllCalls, 2);
      expect(tester.getSize(find.byType(SyncStatus)).height, greaterThan(47));
    });
  });
}
