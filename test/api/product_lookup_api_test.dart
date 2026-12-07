import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:comelo/api/api_client.dart';
import 'package:comelo/api/product_lookup_api.dart';
import 'package:comelo/domain/pantry_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers each path with a status and a body, and keeps the queries.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.routes);

  final Map<String, (int, Object?)> routes;
  final List<Uri> asked = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked.add(options.uri);
    final (status, body) =
        routes[options.uri.path] ?? (404, {'message': 'Not found.'});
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

const _barcodePath = '/api/v1/barcodes/4006381333931';
const _searchPath = '/api/v1/products/search';

void main() {
  late _Adapter adapter;

  GeneratedProductLookupApi api(
    Map<String, (int, Object?)> routes, {
    HttpClientAdapter? override,
  }) {
    adapter = _Adapter(routes);
    final client = buildApi(
      server: 'https://comelo.test',
      token: () async => 'token',
      languageCode: () => 'en',
    );
    client.dio.httpClientAdapter = override ?? adapter;
    return GeneratedProductLookupApi(client);
  }

  test('a barcode found becomes a result with its shape', () async {
    final result = await api({
      _barcodePath: (
        200,
        {
          'barcode': '4006381333931',
          'found': true,
          'name': 'Greek yogurt',
          'brand': 'Fage',
          'quantity': '170 g',
          'shape': 'egg-carton',
          'categories': ['en:dairies'],
        },
      ),
    }).barcode('4006381333931');

    expect(result.barcode, '4006381333931');
    expect(result.found, isTrue);
    expect(result.name, 'Greek yogurt');
    expect(result.brand, 'Fage');
    expect(result.quantity, '170 g');
    expect(result.shape, PackageShape.eggCarton);
  });

  test('a barcode not found has no data and no shape', () async {
    final result = await api({
      _barcodePath: (
        200,
        {
          'barcode': '4006381333931',
          'found': false,
          'name': null,
          'brand': null,
          'quantity': null,
          'shape': null,
          'categories': <String>[],
        },
      ),
    }).barcode('4006381333931');

    expect(result.found, isFalse);
    expect(result.name, isNull);
    expect(result.shape, isNull);
  });

  test('a search by name sends q and returns the proposals', () async {
    final proposals = await api({
      _searchPath: (
        200,
        {
          'results': [
            {
              'barcode': '4006381333931',
              'name': 'Greek yogurt',
              'brand': 'Fage',
              'quantity': '500 g',
              'shape': 'jar',
            },
            {
              'barcode': '5201054017036',
              'name': 'Yogurt',
              'brand': null,
              'quantity': null,
              'shape': null,
            },
          ],
        },
      ),
    }).byName('greek yog');

    expect(adapter.asked.single.queryParameters['q'], 'greek yog');
    expect([for (final p in proposals) p.name], ['Greek yogurt', 'Yogurt']);
    expect(proposals.first.brand, 'Fage');
    expect(proposals.first.quantity, '500 g');
    expect(proposals.first.shape, PackageShape.jar);
    expect(proposals.last.shape, isNull);
  });

  test('422 restricted_barcode and invalid_barcode have their own errors', () {
    expect(
      api({
        _barcodePath: (422, {'error': 'restricted_barcode', 'message': 'x'}),
      }).barcode('4006381333931'),
      throwsA(isA<RestrictedBarcode>()),
    );
    expect(
      api({
        _barcodePath: (422, {'error': 'invalid_barcode', 'message': 'x'}),
      }).barcode('4006381333931'),
      throwsA(isA<InvalidBarcode>()),
    );
  });

  for (final (status, body) in [
    (503, {'error': 'off_unavailable', 'message': 'x'}),
    (429, {'message': 'Too Many Attempts.'}),
  ]) {
    test('$status leaves Open Food Facts unavailable', () {
      expect(
        api({_barcodePath: (status, body)}).barcode('4006381333931'),
        throwsA(isA<LookupUnavailable>()),
      );
      expect(
        api({_searchPath: (status, body)}).byName('yogurt'),
        throwsA(isA<LookupUnavailable>()),
      );
    });
  }

  test('no connection leaves Open Food Facts unavailable', () {
    final offline = api(const {}, override: _OfflineAdapter());
    expect(offline.barcode('4006381333931'), throwsA(isA<LookupUnavailable>()));
    expect(offline.byName('yogurt'), throwsA(isA<LookupUnavailable>()));
  });
}
