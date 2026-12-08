// The morning notifications to schedule: for each household not muted and
// each day of the next week, what is expiring, counted as the "use soon"
// page shows it. Pure: no plugin, no clock of its own.

import 'package:timezone/timezone.dart' as tz;

import '../data/account_models.dart';
import '../domain/urgency.dart';
import '../l10n/app_localizations.dart';
import '../pantry/pantry_view.dart';
import '../sync/rules/state.dart';

/// The rows of a household that one morning tells about.
class DayCounts {
  const DayCounts({
    this.expired = 0,
    this.today = 0,
    this.tomorrow = 0,
    this.later = 0,
    this.laterDays = 0,
  });

  /// Expired before the day.
  final int expired;

  /// Expiring on the day.
  final int today;

  /// Expiring the day after.
  final int tomorrow;

  /// Expiring from two days after the day to [laterDays] after it; only
  /// with the `threshold` scope.
  final int later;

  /// The days of the showcase that [later] looks ahead.
  final int laterDays;

  bool get isEmpty => expired == 0 && today == 0 && tomorrow == 0 && later == 0;
}

/// What [day] (a calendar day) tells about the pantry [shown]: the rows as
/// "use soon" shows them (identical packages are one row), opened or not,
/// by their effective expiry. Rows without an expiry do not count.
DayCounts countsFor(SyncState shown, DateTime day, AppSettings settings) {
  final threshold = settings.notificationScope == 'threshold';
  final laterDays = threshold ? settings.showcaseThresholdDays : 0;
  var expired = 0, today = 0, tomorrow = 0, later = 0;
  for (final row in pantryView(shown).items) {
    final expiry = row.expiry;
    if (expiry == null) continue;
    final days = daysUntil(expiry, day);
    if (days < 0) {
      expired++;
    } else if (days == 0) {
      today++;
    } else if (days == 1) {
      tomorrow++;
    } else if (days <= laterDays) {
      later++;
    }
  }
  return DayCounts(
    expired: expired,
    today: today,
    tomorrow: tomorrow,
    later: later,
    laterDays: laterDays,
  );
}

/// One notification to schedule; [id] depends only on the household and
/// the day.
class PlannedNotification {
  const PlannedNotification(
    this.id,
    this.householdId,
    this.at,
    this.counts,
    this.householdName,
  );

  final int id;
  final String householdId;
  final tz.TZDateTime at;
  final DayCounts counts;
  final String householdName;
}

/// The notifications of the [days] days from [now]'s day, at the
/// notification time of [settings] in the time zone of the account (UTC
/// when the name is unknown), for each household not muted whose pantry
/// is in [shown]. Today is left out once its time has come, and so is a
/// day with nothing to tell.
List<PlannedNotification> planNotifications({
  required Map<String, SyncState> shown,
  required List<HouseholdInfo> households,
  required AppSettings settings,
  required tz.TZDateTime now,
  int days = 7,
}) {
  final location = _location(settings.timezone);
  final local = tz.TZDateTime.from(now, location);
  final (hour, minute) = _time(settings.notificationTime);
  final plan = <PlannedNotification>[];
  for (final household in households) {
    if (household.notificationsMuted) continue;
    final pantry = shown[household.id];
    if (pantry == null) continue;
    for (var i = 0; i < days; i++) {
      final at = tz.TZDateTime(
        location,
        local.year,
        local.month,
        local.day + i,
        hour,
        minute,
      );
      if (!at.isAfter(now)) continue;
      final day = DateTime(at.year, at.month, at.day);
      final counts = countsFor(pantry, day, settings);
      if (counts.isEmpty) continue;
      plan.add(
        PlannedNotification(
          notificationId(household.id, day),
          household.id,
          at,
          counts,
          household.name,
        ),
      );
    }
  }
  return plan;
}

tz.Location _location(String name) {
  try {
    return tz.getLocation(name);
  } on Exception {
    return tz.UTC;
  }
}

/// The hour and minute of `HH:MM`; 08:00 when it cannot be read.
(int, int) _time(String time) {
  final parts = time.split(':');
  final hour = int.tryParse(parts.first);
  final minute = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (hour == null || minute == null) return (8, 0);
  return (hour.clamp(0, 23), minute.clamp(0, 59));
}

/// A non-negative 31-bit id from [householdId] and the calendar [day]
/// (FNV-1a), the same on every run.
int notificationId(String householdId, DateTime day) {
  final key =
      '$householdId/${day.year}-${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
  var hash = 0x811c9dc5;
  for (final unit in key.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}

/// The text of a notification, as "1 expired, 3 today, 2 tomorrow"; the
/// parts that are zero are left out. The title is the household's name.
String notificationBody(AppLocalizations l10n, DayCounts counts) => [
  if (counts.expired > 0) l10n.notificationExpired(counts.expired),
  if (counts.today > 0) l10n.notificationToday(counts.today),
  if (counts.tomorrow > 0) l10n.notificationTomorrow(counts.tomorrow),
  if (counts.later > 0) l10n.notificationLater(counts.later, counts.laterDays),
].join(l10n.notificationSeparator);
