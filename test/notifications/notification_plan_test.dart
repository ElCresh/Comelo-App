import 'package:comelo/data/account_models.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/notifications/notification_plan.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../pantry/pantry_view_test.dart' show id, item, place, product;

const _dueSoon = AppSettings(
  locale: 'en',
  timezone: 'Europe/Rome',
  showcaseThresholdDays: 7,
  notificationsEnabled: true,
  notificationTime: '08:00',
  notificationScope: 'due_soon',
  appearance: 'system',
);

final _threshold = _dueSoon.copyWith(notificationScope: 'threshold');

HouseholdInfo _household(int n, String name, {bool muted = false}) =>
    HouseholdInfo(
      id: id(n),
      name: name,
      role: 'owner',
      notificationsMuted: muted,
      memberCount: 1,
    );

/// A fridge with [items], of products 10 to 19.
SyncState _pantry(List<ItemRow> items) => SyncState(
  places: [place(1, 'Fridge', 0)],
  products: [for (var n = 10; n < 20; n++) product(n, 'Product $n')],
  items: items,
);

void main() {
  setUpAll(tzdata.initializeTimeZones);

  final day = DateTime(2026, 12, 7);

  /// Expired yesterday, three rows today, two tomorrow, one in 5 days.
  final week = _pantry([
    item(20, productId: 10, expiryDate: '2026-12-06'),
    item(21, productId: 11, expiryDate: '2026-12-07'),
    item(22, productId: 12, expiryDate: '2026-12-07'),
    item(23, productId: 13, expiryDate: '2026-12-07'),
    item(24, productId: 14, expiryDate: '2026-12-08'),
    item(25, productId: 15, expiryDate: '2026-12-08'),
    item(26, productId: 16, expiryDate: '2026-12-12'),
    item(27, productId: 17, expiryDate: null),
  ]);

  group('countsFor', () {
    test('due_soon counts expired, today and tomorrow only', () {
      final counts = countsFor(week, day, _dueSoon);
      expect(counts.expired, 1);
      expect(counts.today, 3);
      expect(counts.tomorrow, 2);
      expect(counts.later, 0);
      expect(counts.isEmpty, isFalse);
    });

    test('threshold also counts the rows within the showcase days', () {
      final counts = countsFor(week, day, _threshold);
      expect(counts.expired, 1);
      expect(counts.today, 3);
      expect(counts.tomorrow, 2);
      expect(counts.later, 1);
      expect(counts.laterDays, 7);
    });

    test('beyond the showcase days nothing is counted', () {
      final counts = countsFor(
        week,
        day,
        _threshold.copyWith(showcaseThresholdDays: 4),
      );
      expect(counts.later, 0);
    });

    test('two identical lots are one row', () {
      final counts = countsFor(
        _pantry([
          item(20, productId: 10, count: 2, expiryDate: '2026-12-07'),
          item(21, productId: 10, expiryDate: '2026-12-07'),
        ]),
        day,
        _dueSoon,
      );
      expect(counts.today, 1);
    });

    test('an opened package counts by its effective expiry', () {
      final counts = countsFor(
        _pantry([
          item(
            20,
            expiryDate: '2027-01-30',
            openedOn: '2026-12-05',
            openedShelfLifeDays: 2,
          ),
        ]),
        day,
        _dueSoon,
      );
      expect(counts.today, 1);
    });

    test('without an expiry nothing is counted', () {
      final counts = countsFor(
        _pantry([item(20, expiryDate: null)]),
        day,
        _threshold,
      );
      expect(counts.isEmpty, isTrue);
    });
  });

  group('planNotifications', () {
    late tz.Location rome;
    setUp(() => rome = tz.getLocation('Europe/Rome'));

    /// Expires on 29 March 2027: every day from the 28th on has something.
    final march = _pantry([item(20, expiryDate: '2027-03-29')]);

    test('the first one is tomorrow at 08:00 summer time when 08:00 is '
        'past today', () {
      final plan = planNotifications(
        shown: {id(1): march},
        households: [_household(1, 'Home')],
        settings: _dueSoon,
        now: tz.TZDateTime(rome, 2027, 3, 27, 9),
      );
      expect(plan.first.at.toUtc(), DateTime.utc(2027, 3, 28, 6));
      expect(plan.map((n) => n.at.day), isNot(contains(27)));
      // From the 28th to 2 April, six days after today.
      expect(plan, hasLength(6));
      expect(plan.last.at.toUtc(), DateTime.utc(2027, 4, 2, 6));
      expect(plan.first.householdId, id(1));
      expect(plan.first.householdName, 'Home');
      expect(plan.first.counts.tomorrow, 1);
    });

    test('today is planned while its time has not come', () {
      final plan = planNotifications(
        // Expires on the 27th: something to tell every day.
        shown: {
          id(1): _pantry([item(20, expiryDate: '2027-03-27')]),
        },
        households: [_household(1, 'Home')],
        settings: _dueSoon.copyWith(notificationTime: '09:30'),
        now: tz.TZDateTime(rome, 2027, 3, 27, 9),
      );
      // 09:30 in Rome, still winter time on the 27th.
      expect(plan.first.at.toUtc(), DateTime.utc(2027, 3, 27, 8, 30));
      expect(plan, hasLength(7));
    });

    test('the time zone of the phone does not count', () {
      tz.setLocalLocation(tz.getLocation('America/New_York'));
      addTearDown(() => tz.setLocalLocation(tz.UTC));
      final plan = planNotifications(
        shown: {id(1): march},
        households: [_household(1, 'Home')],
        settings: _dueSoon,
        now: tz.TZDateTime.from(DateTime.utc(2027, 3, 27, 8), tz.local),
      );
      expect(plan.first.at.toUtc(), DateTime.utc(2027, 3, 28, 6));
    });

    test('an unknown time zone is read as UTC', () {
      final plan = planNotifications(
        shown: {id(1): march},
        households: [_household(1, 'Home')],
        settings: _dueSoon.copyWith(timezone: 'Mars/Olympus'),
        now: tz.TZDateTime.from(DateTime.utc(2027, 3, 27, 9), tz.UTC),
      );
      expect(plan.first.at.toUtc(), DateTime.utc(2027, 3, 28, 8));
    });

    test('a muted household has none', () {
      final plan = planNotifications(
        shown: {id(1): march, id(2): march},
        households: [
          _household(1, 'Home'),
          _household(2, 'Lake house', muted: true),
        ],
        settings: _dueSoon,
        now: tz.TZDateTime(rome, 2027, 3, 27, 9),
      );
      expect(plan, isNotEmpty);
      expect(plan.map((n) => n.householdId).toSet(), {id(1)});
    });

    test('a day with nothing to tell has none', () {
      // Expires on the 30th: on the 28th it is two days away.
      final plan = planNotifications(
        shown: {
          id(1): _pantry([item(20, expiryDate: '2027-03-30')]),
        },
        households: [_household(1, 'Home')],
        settings: _dueSoon,
        now: tz.TZDateTime(rome, 2027, 3, 27, 9),
      );
      expect(plan.map((n) => n.at.day), isNot(contains(28)));
      expect(plan.first.at.day, 29);
    });

    test('the ids are stable and differ by household and day', () {
      List<PlannedNotification> plan() => planNotifications(
        shown: {id(1): march, id(2): march},
        households: [_household(1, 'Home'), _household(2, 'Lake house')],
        settings: _dueSoon,
        now: tz.TZDateTime(rome, 2027, 3, 27, 9),
      );
      final first = plan();
      expect(plan().map((n) => n.id), first.map((n) => n.id));
      expect(first.map((n) => n.id).toSet(), hasLength(first.length));
      expect(first.every((n) => n.id >= 0 && n.id < 1 << 31), isTrue);
    });
  });

  group('notificationBody', () {
    const counts = DayCounts(expired: 1, today: 3, tomorrow: 2);

    test('in Italian', () {
      final l10n = lookupAppLocalizations(const Locale('it'));
      expect(notificationBody(l10n, counts), '1 scaduto, 3 oggi, 2 domani');
      expect(
        notificationBody(
          l10n,
          const DayCounts(
            expired: 1,
            today: 3,
            tomorrow: 2,
            later: 4,
            laterDays: 7,
          ),
        ),
        '1 scaduto, 3 oggi, 2 domani, 4 più avanti',
      );
      expect(
        notificationBody(
          l10n,
          const DayCounts(expired: 2, later: 4, laterDays: 7),
        ),
        '2 scaduti, 4 più avanti',
      );
    });

    test('in English', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(notificationBody(l10n, counts), '1 expired, 3 today, 2 tomorrow');
      expect(
        notificationBody(
          l10n,
          const DayCounts(
            expired: 1,
            today: 3,
            tomorrow: 2,
            later: 4,
            laterDays: 7,
          ),
        ),
        '1 expired, 3 today, 2 tomorrow, 4 later',
      );
      expect(
        notificationBody(
          l10n,
          const DayCounts(today: 1, later: 4, laterDays: 7),
        ),
        '1 today, 4 later',
      );
    });
  });
}
