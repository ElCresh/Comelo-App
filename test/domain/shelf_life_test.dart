import 'package:comelo/domain/shelf_life.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseShelfLifeDays', () {
    test('an empty field is no days, and valid', () {
      expect(parseShelfLifeDays(''), (days: null, valid: true));
      expect(parseShelfLifeDays('   '), (days: null, valid: true));
    });

    test('takes whole numbers from 1 to 3650 days', () {
      expect(parseShelfLifeDays('1'), (days: 1, valid: true));
      expect(parseShelfLifeDays(' 7 '), (days: 7, valid: true));
      expect(parseShelfLifeDays('3650'), (days: 3650, valid: true));
    });

    test('refuses numbers out of range', () {
      for (final text in ['0', '3651', '999999999', '99999999999999999999']) {
        expect(parseShelfLifeDays(text), (days: null, valid: false));
      }
    });

    test('refuses text that is not a whole number', () {
      for (final text in ['abc', '-5', '+5', '2.5', '1e3', '5 days']) {
        expect(parseShelfLifeDays(text), (days: null, valid: false));
      }
    });
  });

  test('clampShelfLifeDays keeps values within 1 and 3650', () {
    expect(clampShelfLifeDays(999999999), 3650);
    expect(clampShelfLifeDays(-4), 1);
    expect(clampShelfLifeDays(30), 30);
  });
}
