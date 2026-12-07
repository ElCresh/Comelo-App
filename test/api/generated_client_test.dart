import 'dart:io';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:comelo_api/comelo_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import '../support/shared_files.dart';

/// Converts parsed YAML into plain JSON values (maps, lists, scalars).
Object? _toJson(Object? node) {
  if (node is YamlMap) {
    return {
      for (final entry in node.entries)
        entry.key as String: _toJson(entry.value),
    };
  }
  if (node is YamlList) {
    return [for (final value in node) _toJson(value)];
  }
  return node;
}

void main() {
  late Map<String, Object?> schemas;

  Map<String, Object?> example(String schema) {
    final definition = schemas[schema] as Map<String, Object?>;
    final examples = definition['examples'] as List<Object?>;
    return Map<String, Object?>.from(examples.first as Map);
  }

  T decode<T>(Object? json) =>
      standardSerializers.deserialize(json, specifiedType: FullType(T)) as T;

  setUpAll(() async {
    final root = await comeloSharedRoot();
    final file = File('${root.path}/api/openapi.yaml');
    final contract = _toJson(loadYaml(await file.readAsString())) as Map;
    schemas = Map<String, Object?>.from(
      (contract['components'] as Map)['schemas'] as Map,
    );
  });

  test('a snapshot product with null brand and shape has null fields', () {
    final snapshot = decode<Snapshot>(example('Snapshot'));

    final product = snapshot.products.single;
    expect(product.brand, isNull);
    expect(product.shape, isNull);
    expect(product.resolvedShape, Shape.jar);
    expect(product.typicalShelfLifeDays, isNull);
    expect(snapshot.items.single.openedOn, isNull);
  });

  test('an item with a null expiry and an opening date', () {
    final json = example('Item')
      ..['expiry_date'] = null
      ..['opened_on'] = '2026-12-08'
      ..['opened_shelf_life_days'] = 3;

    final item = decode<Item>(json);

    expect(item.expiryDate, isNull);
    expect(item.openedOn, Date(2026, 12, 8));
    expect(item.openedShelfLifeDays, 3);
  });

  test('a sync response with a reduced result', () {
    final json = example('SyncResponse');
    json['results'] = [example('OperationResult')];

    final response = decode<SyncResponse>(json);

    final result = response.results.single;
    expect(result.status, OperationResultStatusEnum.reduced);
    expect(result.reason, OperationReason.insufficientCount);
    expect(response.cursor, 43);
  });

  test('settings with unknown enum values fall back without errors', () {
    final json = example('Settings')
      ..['appearance'] = 'sepia'
      ..['locale'] = 'es';

    final settings = decode<Settings>(json);

    expect(settings.appearance, SettingsAppearanceEnum.unknownDefaultOpenApi);
    expect(settings.locale, SettingsLocaleEnum.unknownDefaultOpenApi);
  });

  test('an error body', () {
    final error = decode<ApiError>(example('ApiError'));

    expect(error.error, 'not_found');
  });

  test(
    'a sync request with an item.consume operation serializes as the contract',
    () {
      final operation = example('Operation');
      final request = SyncRequest(
        (b) => b
          ..cursor = 42
          ..operations.add(
            OperationEnvelope(
              (o) => o
                ..id = '41d2a6f0-1b3c-4e5d-8f7a-9b0c1d2e3f46'
                ..type = 'item.consume'
                ..occurredAt = DateTime.utc(2026, 12, 6, 8, 42)
                ..data = JsonObject({
                  'item_id': 'b8d0f2a4-6c8e-4a1b-9d3f-5e7a9c1b3d5f',
                  'count': 2,
                }),
            ),
          ),
      );

      final json =
          standardSerializers.serialize(
                request,
                specifiedType: const FullType(SyncRequest),
              )
              as Map<String, Object?>;

      final sent = Map<String, Object?>.from(
        (json['operations'] as List<Object?>).single as Map,
      );
      expect(json['cursor'], 42);
      // RFC 3339 instants: the serializer always writes milliseconds.
      expect(
        DateTime.parse(sent.remove('occurred_at') as String),
        DateTime.parse(operation.remove('occurred_at') as String),
      );
      expect(sent, operation);
    },
  );
}
