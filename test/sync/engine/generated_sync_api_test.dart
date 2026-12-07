import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:comelo/api/api_client.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/sync/engine/sync_api.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import '../../support/shared_files.dart';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';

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

/// Answers every request with [status] and [body], and keeps the requests.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.status, this.body);

  final int status;
  final Object? body;
  final List<({String method, String path, Object? body})> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    Object? sent;
    if (requestStream != null) {
      final bytes = await requestStream.fold<List<int>>(
        [],
        (all, chunk) => all..addAll(chunk),
      );
      sent = jsonDecode(utf8.decode(bytes));
    }
    requests.add((method: options.method, path: options.uri.path, body: sent));
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _OfflineAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => throw const SocketException('No route to host');

  @override
  void close({bool force = false}) {}
}

/// `created_at` and `occurred_at` are compared as instants: the generated
/// client writes milliseconds.
Map<String, Object?> _instants(Map<String, Object?> json) => {
  for (final entry in json.entries)
    entry.key: entry.key == 'created_at' || entry.key == 'occurred_at'
        ? DateTime.parse(entry.value as String)
        : entry.value,
};

void main() {
  late Map<String, Object?> contract;

  Map<String, Object?> schemaExample(String schema) {
    final schemas = (contract['components'] as Map)['schemas'] as Map;
    final examples = (schemas[schema] as Map)['examples'] as List<Object?>;
    return Map<String, Object?>.from(examples.first as Map);
  }

  Map<String, Object?> namedExample(String name) {
    final examples = (contract['components'] as Map)['examples'] as Map;
    return Map<String, Object?>.from((examples[name] as Map)['value'] as Map);
  }

  List<Map<String, Object?>> maps(Object? list) => [
    for (final row in list as List<Object?>)
      Map<String, Object?>.from(row as Map),
  ];

  GeneratedSyncApi syncApi(HttpClientAdapter adapter) {
    final api = buildApi(
      server: 'https://comelo.example',
      token: () async => 'token',
      languageCode: () => 'en',
    );
    api.dio.httpClientAdapter = adapter;
    return GeneratedSyncApi(api);
  }

  setUpAll(() async {
    final root = await comeloSharedRoot();
    final file = File('${root.path}/api/openapi.yaml');
    contract = Map<String, Object?>.from(
      _toJson(loadYaml(await file.readAsString())) as Map,
    );
  });

  test(
    'the request carries the cursor and the operations of the contract',
    () async {
      final example = namedExample('SyncRequestEveryType');
      final adapter = _FakeAdapter(200, namedExample('SyncResponseEveryType'));
      final operations = [
        for (final op in maps(example['operations']))
          PendingOperation.fromJson(op),
      ];

      await syncApi(adapter).sync(home, example['cursor'] as int, operations);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/households/$home/sync');
      final body = request.body as Map<String, Object?>;
      expect(body.keys, unorderedEquals(['cursor', 'operations']));
      expect(body['cursor'], 42);
      expect(
        maps(body['operations']).map(_instants).toList(),
        maps(example['operations']).map(_instants).toList(),
      );
    },
  );

  test('the response becomes results, changes and the cursor', () async {
    final example = namedExample('SyncResponseEveryType');
    final adapter = _FakeAdapter(200, example);

    final response = await syncApi(adapter).sync(home, 42, const []);

    expect([
      for (final r in response.results) r.toJson(),
    ], maps(example['results']));
    expect(response.results[8].status, OperationStatus.reduced);
    expect(response.results.last.status, OperationStatus.duplicate);
    final changes = Map<String, Object?>.from(example['changes'] as Map);
    expect([
      for (final p in response.changes.places) p.toJson(),
    ], maps(changes['places']));
    expect([
      for (final p in response.changes.products) p.toJson(),
    ], maps(changes['products']));
    expect([
      for (final i in response.changes.items) _instants(i.toJson()),
    ], maps(changes['items']).map(_instants).toList());
    expect(response.changes.productAliases, isEmpty);
    expect(response.changes.deletedPlaceIds, [
      '2c7a9e4f-8b1d-4f3a-9e6c-5a4b3c2d1e0f',
    ]);
    expect(response.cursor, 57);
  });

  test('the snapshot becomes the state and the cursor', () async {
    final example = schemaExample('Snapshot');
    final adapter = _FakeAdapter(200, example);

    final snapshot = await syncApi(adapter).snapshot(home);

    expect(adapter.requests.single.method, 'GET');
    expect(adapter.requests.single.path, '/api/v1/households/$home/snapshot');
    expect(snapshot.cursor, 3);
    expect([
      for (final p in snapshot.state.places) p.toJson(),
    ], maps(example['places']));
    expect([
      for (final p in snapshot.state.products) p.toJson(),
    ], maps(example['products']));
    expect([
      for (final i in snapshot.state.items) _instants(i.toJson()),
    ], maps(example['items']).map(_instants).toList());
    expect(snapshot.state.productAliases, isEmpty);
    expect(snapshot.state.deletedPlaces, isEmpty);
  });

  test('invalid_cursor is a validation failure with its code', () async {
    final adapter = _FakeAdapter(422, {
      'error': 'invalid_cursor',
      'message': 'The cursor is not valid for this household.',
      'errors': {
        'cursor': ['The cursor is not valid for this household.'],
      },
    });

    await expectLater(
      syncApi(adapter).sync(home, 99, const []),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.code,
          'code',
          'invalid_cursor',
        ),
      ),
    );
  });

  test('404 and no network are api failures', () async {
    final gone = _FakeAdapter(404, {
      'error': 'not_found',
      'message': 'Not found.',
    });
    await expectLater(
      syncApi(gone).snapshot(home),
      throwsA(isA<NotFoundFailure>()),
    );
    await expectLater(
      syncApi(_OfflineAdapter()).sync(home, 1, const []),
      throwsA(isA<NetworkFailure>()),
    );
  });
}
