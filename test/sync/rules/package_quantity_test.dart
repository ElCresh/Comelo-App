import 'dart:convert';
import 'dart:io';

import 'package:comelo/sync/rules/package_quantity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_files.dart';

Future<void> main() async {
  final root = await comeloSharedRoot();
  final file = File('${root.path}/api/fixtures/package-quantities.json');
  final cases = jsonDecode(file.readAsStringSync()) as List<Object?>;

  test('package quantities follow the shared cases', () {
    expect(cases, isNotEmpty);
    for (final entry in cases) {
      final c = entry as Map<String, Object?>;
      final result = packageUnits(c['text'] as String?);
      expect(
        (result.units, result.unitQuantity),
        (c['units'], c['unit_quantity']),
        reason: jsonEncode(c['text']),
      );
    }
  });
}
