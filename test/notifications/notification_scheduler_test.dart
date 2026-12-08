import 'package:comelo/account/session.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/notifications/notification_scheduler.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../pantry/pantry_view_test.dart' show id, item, place, product;
import '../support/fake_notifications.dart';
import '../support/fake_session.dart';
import '../support/pantry_app.dart' show pantryAccount, pantrySettings;

final _settings = pantrySettings.copyWith(
  notificationsEnabled: true,
  notificationTime: '08:00',
  notificationScope: 'due_soon',
  timezone: 'Europe/Rome',
);

final _home = HouseholdInfo(
  id: id(1),
  name: 'Home',
  role: 'owner',
  notificationsMuted: false,
  memberCount: 1,
);

/// Something expiring on 8 December 2026, the day after the clock.
final _pantry = SyncState(
  places: [place(1, 'Fridge', 0)],
  products: [product(10, 'Milk')],
  items: [item(20, expiryDate: '2026-12-08')],
);

/// 7 December 2026, 11:00 in Rome.
DateTime _clock() => DateTime.utc(2026, 12, 7, 10);

NotificationScheduler _scheduler(
  FakeNotificationPlatform platform, {
  AppSettings? settings,
}) => NotificationScheduler(
  platform: platform,
  clock: _clock,
  inputs: () async => (
    settings: settings ?? _settings,
    households: [_home],
    shown: {_home.id: _pantry},
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tzdata.initializeTimeZones);

  group('reschedule', () {
    test('with the notifications off only clears them', () async {
      final platform = FakeNotificationPlatform();
      await _scheduler(
        platform,
        settings: _settings.copyWith(notificationsEnabled: false),
      ).reschedule();
      expect(platform.calls, ['cancelAll']);
    });

    test('without the permission nothing is scheduled', () async {
      final platform = FakeNotificationPlatform(allowed: false);
      await _scheduler(platform).reschedule();
      expect(platform.calls, contains('cancelAll'));
      expect(platform.scheduled, isEmpty);
    });

    test('schedules the plan after clearing the old one', () async {
      final platform = FakeNotificationPlatform();
      await _scheduler(platform).reschedule();
      expect(platform.calls.first, 'cancelAll');
      expect(platform.scheduled, isNotEmpty);
      final first = platform.scheduled.first;
      // Tomorrow at 08:00 in Rome: today's 08:00 is past.
      expect(first.at.toUtc(), DateTime.utc(2026, 12, 8, 7));
      expect(first.title, 'Home');
      expect(first.body, '1 today');
      expect(first.payload, _home.id);
    });

    test('the body is in the language of the account', () async {
      final platform = FakeNotificationPlatform();
      await _scheduler(
        platform,
        settings: _settings.copyWith(locale: 'it'),
      ).reschedule();
      expect(platform.scheduled.first.body, '1 oggi');
    });

    test('schedule waits a little and reschedules once', () {
      fakeAsync((async) {
        final platform = FakeNotificationPlatform();
        final scheduler = _scheduler(platform)
          ..schedule()
          ..schedule()
          ..schedule();
        async.elapse(const Duration(milliseconds: 100));
        expect(platform.calls, isEmpty);
        async.elapse(notificationDelay);
        expect(platform.calls.where((c) => c == 'cancelAll'), hasLength(1));
        scheduler.dispose();
      });
    });
  });

  group('startNotifications', () {
    late AppDatabase db;
    late PantryStore store;
    late FakeNotificationPlatform platform;
    late FakeSession session;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      store = PantryStore(db);
      await store.claimFor(pantryAccount.userId);
      await store.saveAccount(pantryAccount, _settings);
      await store.replaceHouseholds([_home]);
      platform = FakeNotificationPlatform();
      session = FakeSession(const SignedInState(pantryAccount));
    });

    tearDown(() => db.close());

    ProviderContainer start() {
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sessionProvider.overrideWith(() => session),
          notificationPlatformProvider.overrideWithValue(platform),
          clockProvider.overrideWithValue(_clock),
        ],
      );
      final stop = startNotifications(container);
      addTearDown(() {
        stop();
        container.dispose();
      });
      return container;
    }

    Future<void> idle() => Future<void>.delayed(Duration.zero);

    test('signing out clears the notifications', () async {
      start();
      await idle();
      platform.calls.clear();

      session.emit(const SignedOutState());
      await idle();

      expect(platform.calls, ['cancelAll']);
    });

    test('the notification that opened the app, and the ones tapped '
        'while it runs, ask for their household', () async {
      platform.launchedWith = id(1);
      final container = start();
      await idle();
      await idle();
      expect(container.read(notificationTapProvider), id(1));

      container.read(notificationTapProvider.notifier).clear();
      platform.onTap!(id(2));
      expect(container.read(notificationTapProvider), id(2));
    });

    test('at launch the permission is asked once when the notifications '
        'are on', () async {
      start();
      for (var i = 0; i < 5; i++) {
        await idle();
      }
      expect(platform.calls.where((c) => c == 'requestPermission'), [
        'requestPermission',
      ]);
      expect(await store.preference(notificationPermissionAskedKey), isNotNull);
    });

    test('at launch the permission is not asked again', () async {
      await store.setPreference(notificationPermissionAskedKey, '1');
      start();
      for (var i = 0; i < 5; i++) {
        await idle();
      }
      expect(platform.calls, isNot(contains('requestPermission')));
    });

    test('at launch the permission is not asked when the notifications '
        'are off', () async {
      await store.saveSettings(_settings.copyWith(notificationsEnabled: false));
      start();
      for (var i = 0; i < 5; i++) {
        await idle();
      }
      expect(platform.calls, isNot(contains('requestPermission')));
    });
  });
}
