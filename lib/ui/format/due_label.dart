import 'package:intl/intl.dart';

import '../../domain/pantry_item.dart';
import '../../domain/urgency.dart';
import '../../l10n/app_localizations.dart';

/// Human-readable label for an expiry date, relative to [now].
///
/// Urgency and day counting come from the domain layer; this only maps the
/// result to localized text.
String dueLabel(
  AppLocalizations l10n,
  String locale,
  ExpiryDate? expiry, {
  required DateTime now,
  required int thresholdDays,
}) {
  switch (urgencyOf(expiry, now: now, thresholdDays: thresholdDays)) {
    case Urgency.none:
      return l10n.noDate;
    case Urgency.expired:
      return l10n.expired;
    case Urgency.today:
      return l10n.today;
    case Urgency.tomorrow:
      return l10n.tomorrow;
    case Urgency.soon:
      return l10n.inDays(daysUntil(expiry!, now));
    case Urgency.later:
      final format = expiry!.monthOnly
          ? DateFormat.yMMM(locale)
          : DateFormat.yMMMd(locale);
      return format.format(expiry.effectiveDate);
  }
}
