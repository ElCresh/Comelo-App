import 'dart:convert';
import 'dart:typed_data';

import 'package:comelo/api/api_client.dart';
import 'package:comelo/api/api_error.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with a fixed response, or throws [error].
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter({
    this.status = 200,
    this.body = '{}',
    this.headers = const {},
    this.error,
  });

  final int status;
  final String body;
  final Map<String, List<String>> headers;
  final DioExceptionType? error;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    if (error != null) {
      throw DioException(requestOptions: options, type: error!);
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<ApiFailure> _failureOf(_FakeAdapter adapter) async {
  final api = buildApi(
    server: 'https://example.test',
    token: () async => 't',
    languageCode: () => 'it',
  );
  api.dio.httpClientAdapter = adapter;
  try {
    await api.getInstanceApi().getInstance();
  } on DioException catch (e) {
    return apiFailureFrom(e);
  }
  fail('the request did not fail');
}

void main() {
  test('401 is unauthenticated', () async {
    final failure = await _failureOf(
      _FakeAdapter(
        status: 401,
        body: '{"error":"unauthenticated","message":"Unauthenticated."}',
      ),
    );

    expect(failure, isA<UnauthenticatedFailure>());
  });

  test('404 is not found', () async {
    final failure = await _failureOf(
      _FakeAdapter(
        status: 404,
        body: '{"error":"not_found","message":"Not found."}',
      ),
    );

    expect(failure, isA<NotFoundFailure>());
  });

  test('422 with field errors is a validation failure with its code', () async {
    final failure = await _failureOf(
      _FakeAdapter(
        status: 422,
        body: jsonEncode({
          'error': 'two_factor_required',
          'message': 'Two-factor code required.',
          'errors': {
            'two_factor_code': ['The two factor code field is required.'],
          },
        }),
      ),
    );

    expect(failure, isA<ValidationFailure>());
    final validation = failure as ValidationFailure;
    expect(validation.code, 'two_factor_required');
    expect(validation.fields, {
      'two_factor_code': ['The two factor code field is required.'],
    });
  });

  test(
    '422 without field errors is a validation failure with no fields',
    () async {
      final failure = await _failureOf(
        _FakeAdapter(
          status: 422,
          body: '{"error":"invalid_cursor","message":"Invalid cursor."}',
        ),
      );

      expect(failure, isA<ValidationFailure>());
      final validation = failure as ValidationFailure;
      expect(validation.code, 'invalid_cursor');
      expect(validation.fields, isEmpty);
    },
  );

  test('429 carries Retry-After', () async {
    final failure = await _failureOf(
      _FakeAdapter(
        status: 429,
        body: '{"error":"too_many_requests","message":"Slow down."}',
        headers: {
          'retry-after': ['30'],
        },
      ),
    );

    expect(failure, isA<RateLimitedFailure>());
    expect(
      (failure as RateLimitedFailure).retryAfter,
      const Duration(seconds: 30),
    );
  });

  test('a connection timeout is a network failure', () async {
    final failure = await _failureOf(
      _FakeAdapter(error: DioExceptionType.connectionTimeout),
    );

    expect(failure, isA<NetworkFailure>());
  });

  test('500 with a body that is not JSON is a server failure', () async {
    final failure = await _failureOf(
      _FakeAdapter(status: 500, body: '<html>Server Error</html>'),
    );

    expect(failure, isA<ServerFailure>());
    final server = failure as ServerFailure;
    expect(server.status, 500);
    expect(server.code, isNull);
  });

  test('requests carry the language, the token and the base url', () async {
    final adapter = _FakeAdapter(
      body:
          '{"registration_open":true,"version":"0.1.0",'
          '"source_url":"https://example.test/source"}',
    );
    final api = buildApi(
      server: 'https://example.test/',
      token: () async => 't',
      languageCode: () => 'it',
    );
    api.dio.httpClientAdapter = adapter;

    await api.getInstanceApi().getInstance();

    final request = adapter.lastRequest!;
    expect(request.headers['Accept-Language'], 'it');
    expect(request.headers['Authorization'], 'Bearer t');
    expect(request.headers['Accept'], 'application/json');
    expect(request.uri.toString(), 'https://example.test/api/v1/instance');
  });

  test('without a token there is no Authorization header', () async {
    final adapter = _FakeAdapter(
      body:
          '{"registration_open":true,"version":"0.1.0",'
          '"source_url":"https://example.test/source"}',
    );
    final api = buildApi(
      server: 'https://example.test',
      token: () async => null,
      languageCode: () => 'es',
    );
    api.dio.httpClientAdapter = adapter;

    await api.getInstanceApi().getInstance();

    final request = adapter.lastRequest!;
    expect(request.headers.containsKey('Authorization'), isFalse);
    expect(request.headers['Accept-Language'], 'en');
  });

  test('timeouts are 10 s to connect and 30 s to receive', () {
    final api = buildApi(
      server: 'https://example.test',
      token: () async => null,
      languageCode: () => 'en',
    );

    expect(api.dio.options.connectTimeout, const Duration(seconds: 10));
    expect(api.dio.options.receiveTimeout, const Duration(seconds: 30));
  });
}
