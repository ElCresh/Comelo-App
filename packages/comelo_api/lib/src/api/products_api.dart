//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:comelo_api/src/api_util.dart';
import 'package:comelo_api/src/model/api_error.dart';
import 'package:comelo_api/src/model/product_search.dart';
import 'package:comelo_api/src/model/validation_error.dart';

class ProductsApi {

  final Dio _dio;

  final Serializers _serializers;

  const ProductsApi(this._dio, this._serializers);

  /// Search Open Food Facts products by name
  /// Products of Open Food Facts whose name matches &#x60;q&#x60;, used to propose the fields of a new product (data under the ODbL; credit Open Food Facts). The device never contacts Open Food Facts directly.  The server normalizes the text (lower case, characters of the search query syntax removed, spaces collapsed) and searches in the language of the account (&#x60;locale&#x60;; the server default when it is not set), with English as a fallback. Results without a product barcode (missing, invalid or in-store codes) or without a name are excluded; at most 10 are returned. Answers are cached by normalized text and language for 7 days, so the same search does not ask Open Food Facts again.  Searches that are not in the cache count towards a limit of the whole instance (&#x60;COMELO_OFF_SEARCHES_PER_MINUTE&#x60;, 8 by default, under the limit Open Food Facts sets for searches); when it is reached, or Open Food Facts does not answer, the answer is 503 &#x60;search_unavailable&#x60;. Each person can search at most 10 times a minute (429). 
  ///
  /// Parameters:
  /// * [q] - Text to search, 3 to 100 characters after trimming.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [ProductSearch] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<ProductSearch>> searchProducts({ 
    required String q,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/products/search';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      r'q': encodeQueryParameter(_serializers, q, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    ProductSearch? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(ProductSearch),
      ) as ProductSearch;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<ProductSearch>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
