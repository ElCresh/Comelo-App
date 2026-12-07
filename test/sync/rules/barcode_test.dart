import 'dart:convert';
import 'dart:io';

import 'package:comelo/sync/rules/barcode.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_files.dart';

Future<void> main() async {
  final root = await comeloSharedRoot();
  final file = File('${root.path}/api/fixtures/barcodes.json');
  final cases = jsonDecode(file.readAsStringSync()) as List<Object?>;

  for (final entry in cases) {
    final c = entry as Map<String, Object?>;
    final code = c['code'] as String;
    test('barcode "$code"', () {
      expect(normalizeBarcode(code), c['normalized']);
      expect(isRestrictedBarcode(code), c['restricted']);
    });
  }
}
