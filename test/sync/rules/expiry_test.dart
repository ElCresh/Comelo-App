import 'dart:convert';
import 'dart:io';

import 'package:comelo/sync/rules/expiry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_files.dart';

Future<void> main() async {
  final root = await comeloSharedRoot();
  final file = File('${root.path}/api/fixtures/effective-expiry.json');
  final cases = jsonDecode(file.readAsStringSync()) as List<Object?>;

  for (final entry in cases) {
    final c = entry as Map<String, Object?>;
    final key = jsonEncode([
      c['expiry_date'],
      c['expiry_month_only'],
      c['opened_on'],
      c['opened_shelf_life_days'],
    ]);
    test('effective expiry $key', () {
      expect(
        effectiveExpiry(
          expiryDate: c['expiry_date'] as String?,
          expiryMonthOnly: c['expiry_month_only'] as bool,
          openedOn: c['opened_on'] as String?,
          openedShelfLifeDays: c['opened_shelf_life_days'] as int?,
        ),
        c['expected'],
      );
    });
  }

  test('days out of range from another client do not throw', () {
    expect(
      effectiveExpiry(openedOn: '2026-12-05', openedShelfLifeDays: 999999999),
      '2036-12-02',
    );
    expect(
      effectiveExpiry(
        expiryDate: '2027-01-10',
        openedOn: '2026-12-05',
        openedShelfLifeDays: 999999999,
      ),
      '2027-01-10',
    );
  });
}
