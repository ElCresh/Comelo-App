import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/l10n/app_localizations_en.dart';
import 'package:comelo/l10n/app_localizations_it.dart';
import 'package:comelo/ui/format/due_label.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final now = DateTime(2026, 12, 5);
  const threshold = 7;

  setUpAll(() async {
    await initializeDateFormatting('it');
    await initializeDateFormatting('en');
  });

  String it(ExpiryDate? e) => dueLabel(AppLocalizationsIt(), 'it', e,
      now: now, thresholdDays: threshold);
  String en(ExpiryDate? e) => dueLabel(AppLocalizationsEn(), 'en', e,
      now: now, thresholdDays: threshold);

  test('expired', () => expect(it(ExpiryDate(DateTime(2026, 12, 4))), 'Scaduto'));
  test('today', () => expect(it(ExpiryDate(DateTime(2026, 12, 5))), 'Oggi'));
  test('tomorrow',
      () => expect(it(ExpiryDate(DateTime(2026, 12, 6))), 'Domani'));
  test('in 3 days (it)',
      () => expect(it(ExpiryDate(DateTime(2026, 12, 8))), 'tra 3 giorni'));
  test('in 3 days (en)',
      () => expect(en(ExpiryDate(DateTime(2026, 12, 8))), 'in 3 days'));
  test('later with day',
      () => expect(it(ExpiryDate(DateTime(2027, 3, 12))), '12 mar 2027'));
  test('later month only', () {
    expect(it(ExpiryDate(DateTime(2027, 3, 1), monthOnly: true)), 'mar 2027');
  });
  test('no date', () => expect(it(null), 'Senza data'));
}
