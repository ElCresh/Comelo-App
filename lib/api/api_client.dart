import 'dart:convert';

import 'package:comelo_api/comelo_api.dart';
import 'package:dio/dio.dart';

import '../config/server.dart';

/// Client of the Comelo API on [server].
///
/// [token] is read before every request; when it returns a token the request
/// carries `Authorization: Bearer <token>`. [languageCode] is the language of
/// the app, sent as `Accept-Language` (`it` or `en`).
ComeloApi buildApi({
  required String server,
  required Future<String?> Function() token,
  required String Function() languageCode,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl(server),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  )..transformer = _LenientJsonTransformer();
  return ComeloApi(
    dio: dio,
    interceptors: [_HeadersInterceptor(token, languageCode)],
  );
}

class _HeadersInterceptor extends Interceptor {
  _HeadersInterceptor(this._token, this._languageCode);

  final Future<String?> Function() _token;
  final String Function() _languageCode;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['Accept'] = 'application/json';
    options.headers['Accept-Language'] = _languageCode() == 'it' ? 'it' : 'en';
    final token = await _token();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Decodes JSON bodies like the default transformer, but keeps a body that
/// is labelled as JSON and is not valid JSON as text, so that the status of
/// the response is not lost.
class _LenientJsonTransformer extends FusedTransformer {
  @override
  Future<dynamic> transformResponse(
    RequestOptions options,
    ResponseBody responseBody,
  ) async {
    final contentType = responseBody.headers[Headers.contentTypeHeader]?.first;
    if (options.responseType != ResponseType.json ||
        !Transformer.isJsonMimeType(contentType) ||
        options.responseDecoder != null) {
      return super.transformResponse(options, responseBody);
    }
    final bytes = await responseBody.stream.fold<List<int>>(
      <int>[],
      (all, chunk) => all..addAll(chunk),
    );
    final text = utf8.decode(bytes, allowMalformed: true);
    if (text.trim().isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return text;
    }
  }
}
