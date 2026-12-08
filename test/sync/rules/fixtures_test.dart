import 'dart:convert';
import 'dart:io';

import 'package:comelo/sync/rules/apply_batch.dart';
import 'package:comelo/sync/rules/operation_validators.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/shared_files.dart';

/// The sync fixtures of Comelo-Shared. A new fixture fails the first test
/// until it is listed here.
const fixtures = [
  '01-add-new-item',
  '02-add-increments-item',
  '03-add-reopens-closed-item',
  '04-two-devices-consume',
  '05-consume-more-than-left',
  '06-duplicate-operation',
  '07-open-splits-item',
  '08-open-on-empty-item',
  '09-move-part',
  '10-move-merges-into-target',
  '11-update-last-received-wins',
  '12-duplicate-barcode-merge',
  '13-delete-non-empty-place',
  '14-consume-closed-item',
  '15-add-into-deleted-place',
  '16-grouped-row-two-devices-consume',
  '17-grouped-row-reduced',
  '18-grouped-row-open-closed-target',
  '19-invalid-operation-does-not-block',
  '20-move-target-mismatch',
  '21-move-reduced',
  '22-move-into-deleted-place',
  '23-add-creates-pieces-item',
  '24-consume-one-piece',
  '25-split-unopened-item',
  '26-split-opened-item',
  '27-split-rejections',
  '28-pieces-and-packages-not-identical',
  '29-move-into-item-with-other-sign',
  '30-product-units-per-package',
  '31-add-without-counts-pieces',
];

/// Mirrors `canonical` in tools/sync-fixtures.test.mjs: arrays are compared
/// regardless of order.
Map<String, Object?> canonical(Map<String, Object?> state) {
  List<Object?> byKey(Object? list, String key) => [...list as List<Object?>]
    ..sort(
      (a, b) =>
          ((a as Map)[key] as String).compareTo((b as Map)[key] as String),
    );
  List<Object?> sorted(Object? list) =>
      [...list as List<Object?>]
        ..sort((a, b) => (a as String).compareTo(b as String));
  return {
    'places': byKey(state['places'], 'id'),
    'deleted_places': byKey(state['deleted_places'], 'id'),
    'products': byKey(state['products'], 'id'),
    'items': byKey(state['items'], 'id'),
    'product_aliases': byKey(state['product_aliases'], 'old_product_id'),
    'applied_operation_ids': sorted(state['applied_operation_ids']),
    'other_household_ids': sorted(state['other_household_ids']),
  };
}

void main() {
  late Directory root;

  setUpAll(() async {
    root = await comeloSharedRoot();
  });

  Map<String, Object?> loadFixture(String name) {
    final file = File('${root.path}/api/fixtures/sync/$name.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  }

  List<Map<String, Object?>> requestsOf(Map<String, Object?> fixture) => [
    for (final request in fixture['requests'] as List<Object?>)
      request as Map<String, Object?>,
  ];

  test('the sync fixtures are exactly the documented set', () {
    expect(syncFixtureNames(root), fixtures);
  });

  for (final name in fixtures) {
    test('sync fixture $name', () {
      final fixture = loadFixture(name);
      final initial = fixture['initial'] as Map<String, Object?>;
      final initialJson = jsonEncode(initial);
      var state = SyncState.fromJson(initial);
      for (final (i, request) in requestsOf(fixture).indexed) {
        final operations = [
          for (final op in request['operations'] as List<Object?>)
            op as Map<String, Object?>,
        ];
        final operationsJson = jsonEncode(operations);
        final before = jsonEncode(state.toJson());
        final out = applyBatch(
          state,
          operations,
          now: request['received_at'] as String,
        );
        expect(
          [for (final result in out.results) result.toJson()],
          request['expected_results'],
          reason: '$name request $i (${request['device']}) results',
        );
        expect(
          jsonEncode(state.toJson()),
          before,
          reason: 'the input state is unchanged',
        );
        expect(
          jsonEncode(operations),
          operationsJson,
          reason: 'the input operations are unchanged',
        );
        state = out.state;
      }
      expect(
        canonical(state.toJson()),
        canonical(fixture['expected'] as Map<String, Object?>),
        reason: '$name final state',
      );
      expect(jsonEncode(initial), initialJson);
    });
  }

  test('fixture operations are valid unless rejected as invalid', () {
    const invalid = {'invalid_data', 'unsupported_operation'};
    var checked = 0;
    for (final name in fixtures) {
      for (final (i, request) in requestsOf(loadFixture(name)).indexed) {
        final operations = request['operations'] as List<Object?>;
        final expected = request['expected_results'] as List<Object?>;
        for (final (j, operation) in operations.indexed) {
          final result = expected[j] as Map<String, Object?>;
          final rejectedAsInvalid =
              result['status'] == 'rejected' &&
              invalid.contains(result['reason']);
          expect(
            isValidOperation(operation as Map<String, Object?>),
            !rejectedAsInvalid,
            reason: '$name request $i operation $j',
          );
          checked++;
        }
      }
    }
    expect(checked, greaterThan(0));
  });
}
