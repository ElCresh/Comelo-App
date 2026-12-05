import 'pantry_item.dart';

enum Urgency { expired, today, tomorrow, soon, later, none }

/// Whole calendar days from [now]'s day to the expiry day (negative if past).
/// Both days are rebuilt as UTC midnights so daylight-saving changes
/// (23/25-hour local days) cannot skew the count.
int daysUntil(ExpiryDate expiry, DateTime now) {
  final target = expiry.effectiveDate;
  final from = DateTime.utc(now.year, now.month, now.day);
  final to = DateTime.utc(target.year, target.month, target.day);
  return to.difference(from).inDays;
}

Urgency urgencyOf(
  ExpiryDate? expiry, {
  required DateTime now,
  required int thresholdDays,
}) {
  if (expiry == null) return Urgency.none;
  final days = daysUntil(expiry, now);
  if (days < 0) return Urgency.expired;
  if (days == 0) return Urgency.today;
  if (days == 1) return Urgency.tomorrow;
  if (days <= thresholdDays) return Urgency.soon;
  return Urgency.later;
}

/// Items to show in the "use soon" showcase: expired, today, tomorrow and
/// soon, ordered by expiry day and then by name (case-insensitive).
List<PantryItem> showcaseItems(
  List<PantryItem> items, {
  required DateTime now,
  required int thresholdDays,
}) {
  const shown = {
    Urgency.expired,
    Urgency.today,
    Urgency.tomorrow,
    Urgency.soon,
  };
  final result = items
      .where(
        (i) => shown.contains(
          urgencyOf(i.expiry, now: now, thresholdDays: thresholdDays),
        ),
      )
      .toList();
  result.sort(compareByExpiryThenName);
  return result;
}

/// Orders items by expiry day (undated last), breaking ties by name without
/// regard to case. Shared by the showcase and the pad so they agree.
int compareByExpiryThenName(PantryItem a, PantryItem b) {
  final da = a.expiry?.effectiveDate;
  final db = b.expiry?.effectiveDate;
  if (da != db) {
    if (da == null) return 1;
    if (db == null) return -1;
    final byDate = da.compareTo(db);
    if (byDate != 0) return byDate;
  }
  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
}
