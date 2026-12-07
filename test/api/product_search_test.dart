import 'dart:io';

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
  test('the found example of GET /products/search deserializes', () async {
    final root = await comeloSharedRoot();
    final file = File('${root.path}/api/openapi.yaml');
    final contract = _toJson(loadYaml(await file.readAsString())) as Map;

    final operation =
        ((contract['paths'] as Map)['/products/search'] as Map)['get'] as Map;
    final ok = (operation['responses'] as Map)['200'] as Map;
    final examples =
        ((ok['content'] as Map)['application/json'] as Map)['examples'] as Map;
    final found = (examples['found'] as Map)['value'] as Map;
    final expectedLength = (found['results'] as List).length;

    final search =
        standardSerializers.deserialize(
              found,
              specifiedType: const FullType(ProductSearch),
            )
            as ProductSearch;

    expect(search.results, hasLength(expectedLength));
    expect(search.results.first.barcode, '4006381333931');
    expect(search.results.first.name, 'Greek yogurt');
    expect(search.results.last.brand, isNull);
  });
}
