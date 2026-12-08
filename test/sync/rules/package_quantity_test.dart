import 'dart:convert';
import 'dart:io';

import 'package:comelo/sync/rules/package_quantity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_files.dart';

Future<void> main() async {
  final root = await comeloSharedRoot();
  final file = File('${root.path}/api/fixtures/package-quantities.json');
  final cases = jsonDecode(file.readAsStringSync()) as List<Object?>;

  test('counts too long for an int are ignored', () {
    expect(packageUnits('99999999999999999999 x 5'), (
      units: null,
      unitQuantity: null,
    ));
    expect(packageUnits('99999999999999999999 x 5 g, 3 x 5 g'), (
      units: 3,
      unitQuantity: '5 g',
    ));
  });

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
