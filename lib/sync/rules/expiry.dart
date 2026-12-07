// Effective expiry, mirrors effectiveExpiry in tools/openapi.test.mjs of
// Comelo-Shared (cases in api/fixtures/effective-expiry.json).

import '../../domain/shelf_life.dart';

DateTime _parse(String date) {
  final parts = date.split('-').map(int.parse).toList();
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

String _format(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

/// The date an item should be eaten by, as `YYYY-MM-DD`: the earlier of the
/// printed expiry (the last day of its month when [expiryMonthOnly]) and
/// [openedOn] plus [openedShelfLifeDays]; null when neither is known.
///
/// Days out of range (written by a client that does not bound them) are
/// clamped, so the date always exists.
String? effectiveExpiry({
  String? expiryDate,
  bool expiryMonthOnly = false,
  String? openedOn,
  int? openedShelfLifeDays,
}) {
  DateTime? printed;
  if (expiryDate != null) {
    final date = _parse(expiryDate);
    // Day 0 of the next month is the last day of this month.
    printed = expiryMonthOnly
        ? DateTime.utc(date.year, date.month + 1, 0)
        : date;
  }
  DateTime? opened;
  if (openedOn != null && openedShelfLifeDays != null) {
    final date = _parse(openedOn);
    opened = DateTime.utc(
      date.year,
      date.month,
      date.day + clampShelfLifeDays(openedShelfLifeDays),
    );
  }
  final candidates = [?printed, ?opened];
  if (candidates.isEmpty) return null;
  return _format(candidates.reduce((a, b) => b.isBefore(a) ? b : a));
}
