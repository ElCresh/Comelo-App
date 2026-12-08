//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:comelo_api/src/api_util.dart';
import 'package:comelo_api/src/model/api_error.dart';
import 'package:comelo_api/src/model/barcode_lookup.dart';
import 'package:comelo_api/src/model/validation_error.dart';

class BarcodesApi {

  final Dio _dio;

  final Serializers _serializers;

  const BarcodesApi(this._dio, this._serializers);

  /// Product data for a barcode
  /// Product data from Open Food Facts, used to propose the fields of a new product. The server normalizes the code to EAN-13 (12 and 8 digit codes are padded with leading zeros) and answers from its shared cache; on a miss it asks Open Food Facts and caches the answer, \&quot;not found\&quot; included (&#x60;found: false&#x60;, retried after 1 day). The device never contacts Open Food Facts directly.  Codes that are not 8, 12 or 13 digits are 422 &#x60;invalid_barcode&#x60;. In-store and restricted-circulation codes (EAN-13 prefixes &#x60;02&#x60;, &#x60;04&#x60;, &#x60;20&#x60;-&#x60;29&#x60;, such as variable-weight labels from the deli counter) do not identify a product: they are never looked up and are 422 &#x60;restricted_barcode&#x60;; the product is then created without a barcode. EAN-8 codes are never restricted: store-brand products carry them, so they are normalized to 13 digits and looked up like any other. 
  ///
  /// Parameters:
  /// * [code] - Barcode as scanned. Digits only, 8, 12 or 13 long; normalized to EAN-13.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [BarcodeLookup] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<BarcodeLookup>> lookupBarcode({ 
    required String code,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/barcodes/{code}'.replaceAll('{' r'code' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, code, const FullType(String)).toString()),);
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

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    BarcodeLookup? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(BarcodeLookup),
      ) as BarcodeLookup;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<BarcodeLookup>(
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
