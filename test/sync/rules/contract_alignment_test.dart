// The enums and limits written by hand in the app, checked against the
// pinned copy of api/openapi.yaml, as the sync fixtures are read.

import 'dart:io';

import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/domain/place.dart';
import 'package:comelo/sync/rules/operation_validators.dart';
import 'package:comelo_api/comelo_api.dart' show OperationReason;
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import '../../support/shared_files.dart';

const _uuid = '3f9d7b5a-1c3e-4a6f-8d2b-4e6a8c0e2f4a';

void main() {
  late Map<Object?, Object?> schemas;

  setUpAll(() async {
    final root = await comeloSharedRoot();
    final file = File('${root.path}/api/openapi.yaml');
    final contract = loadYaml(await file.readAsString()) as Map;
    schemas = (contract['components'] as Map)['schemas'] as Map;
  });

  Map<Object?, Object?> schema(String name) =>
      schemas[name]! as Map<Object?, Object?>;

  List<String> enumOf(String name) => [
    for (final value in schema(name)['enum']! as List) value as String,
  ];

  test('PlaceType has the values of the contract, in order', () {
    expect([for (final t in PlaceType.values) t.name], enumOf('PlaceType'));
  });

  test('ItemSplitData limits match the contract', () {
    final properties = schema('ItemSplitData')['properties']! as Map;
    final units = properties['units_per_package']! as Map;
    expect(units['type'], 'integer');
    expect(units['minimum'], 2);
    expect(units['maximum'], 99);
    expect(schema('ItemSplitData')['required'], contains('new_item_id'));
  });

  test('already_split is a reason of the contract and of the client', () {
    expect(enumOf('OperationReason'), contains('already_split'));
    expect(OperationReason.alreadySplit.name, 'alreadySplit');
  });

  test('the package shapes are the Shape of the contract, in order', () {
    expect([for (final s in PackageShape.values) s.assetName], enumOf('Shape'));
  });

  /// Checks every property of the schema [name] but the ids against
  /// [accepts], which says whether the app takes a value for a field.
  void expectFieldsMatch(
    String name,
    bool Function(String field, Object? value) accepts,
  ) {
    final properties = schema(name)['properties']! as Map;
    for (final MapEntry(:key, :value) in properties.entries) {
      final field = key as String;
      final property = value as Map;
      if (property['format'] == 'uuid') continue;
      final rule = _Rule.of(property, schema);
      bool takes(Object? v) => accepts(field, v);
      final where = '$name.$field';

      expect(takes(null), rule.nullable, reason: '$where null');
      final values = rule.values;
      if (values != null) {
        for (final v in values) {
          expect(takes(v), isTrue, reason: '$where $v');
        }
        expect(takes('not-a-value'), isFalse, reason: '$where unknown value');
      }
      if (rule.type == 'string' && values == null) {
        final max = rule.maxLength;
        if (max != null) {
          expect(takes('x' * max), isTrue, reason: '$where at $max');
          expect(takes('x' * (max + 1)), isFalse, reason: '$where over $max');
          // The contract counts code points, not UTF-16 units.
          expect(takes('😀' * max), isTrue, reason: '$where $max emoji');
        }
        final min = rule.minLength;
        if (min != null && min > 0) {
          expect(takes('x' * (min - 1)), isFalse, reason: '$where under $min');
        }
        expect(takes(1), isFalse, reason: '$where a number');
      }
      if (rule.type == 'integer') {
        final min = rule.minimum;
        expect(takes(min ?? 0), isTrue, reason: '$where at ${min ?? 0}');
        if (min != null) {
          expect(takes(min - 1), isFalse, reason: '$where under $min');
        }
        expect(takes('1'), isFalse, reason: '$where a string');
      }
    }
  }

  /// Whether a whole operation of [type] is valid, with [field] set to
  /// [value] over the first example of [dataSchema].
  bool Function(String, Object?) operationAccepts(
    String type,
    String dataSchema,
  ) {
    final example = Map<String, Object?>.from(
      (schema(dataSchema)['examples']! as List).first as Map,
    );
    return (field, value) => isValidOperation({
      'id': _uuid,
      'type': type,
      'occurred_at': '2026-12-07T10:00:00.000Z',
      'data': {...example, field: value},
    });
  }

  test('place.create takes what PlaceCreateData takes', () {
    expectFieldsMatch(
      'PlaceCreateData',
      operationAccepts('place.create', 'PlaceCreateData'),
    );
  });

  test('place.update takes what PlaceUpdateData takes', () {
    expectFieldsMatch(
      'PlaceUpdateData',
      operationAccepts('place.update', 'PlaceUpdateData'),
    );
    expectFieldsMatch('PlaceUpdateData', isValidPlaceField);
  });

  test('product.create takes what ProductCreateData takes', () {
    expectFieldsMatch(
      'ProductCreateData',
      operationAccepts('product.create', 'ProductCreateData'),
    );
  });

  test('product.update takes what ProductUpdateData takes', () {
    expectFieldsMatch(
      'ProductUpdateData',
      operationAccepts('product.update', 'ProductUpdateData'),
    );
    expectFieldsMatch('ProductUpdateData', isValidProductField);
  });

  test('a product name may be null, as in the contract', () {
    for (final name in ['ProductCreateData', 'ProductUpdateData']) {
      final nameField = (schema(name)['properties']! as Map)['name'] as Map;
      expect(nameField['type'], contains('null'), reason: name);
    }
    expect(isValidProductField('name', null), isTrue);
    expect(isValidProductField('name', ''), isFalse);
  });
}

/// What a property of the contract allows.
class _Rule {
  _Rule({
    required this.type,
    required this.nullable,
    this.values,
    this.maxLength,
    this.minLength,
    this.minimum,
  });

  /// Reads [property], following one `$ref` or an `anyOf` of a `$ref` and
  /// `null`.
  factory _Rule.of(
    Map<Object?, Object?> property,
    Map<Object?, Object?> Function(String name) schema,
  ) {
    var nullable = false;
    var p = property;
    final anyOf = p['anyOf'] as List?;
    if (anyOf != null) {
      nullable = anyOf.any((o) => (o as Map)['type'] == 'null');
      p = anyOf.firstWhere((o) => (o as Map)['type'] != 'null') as Map;
    }
    final ref = p['\$ref'] as String?;
    if (ref != null) p = schema(ref.split('/').last);
    final type = p['type'];
    String? base;
    if (type is List) {
      nullable = nullable || type.contains('null');
      base = type.firstWhere((t) => t != 'null') as String;
    } else {
      base = type as String?;
    }
    final values = p['enum'] as List?;
    return _Rule(
      type: base,
      nullable: nullable,
      values: values?.cast<String>(),
      maxLength: p['maxLength'] as int?,
      minLength: p['minLength'] as int?,
      minimum: p['minimum'] as int?,
    );
  }

  final String? type;
  final bool nullable;
  final List<String>? values;
  final int? maxLength;
  final int? minLength;
  final int? minimum;
}
