//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:comelo_api/src/api_util.dart';
import 'package:comelo_api/src/model/api_error.dart';
import 'package:comelo_api/src/model/snapshot.dart';
import 'package:comelo_api/src/model/sync_request.dart';
import 'package:comelo_api/src/model/sync_response.dart';
import 'package:comelo_api/src/model/validation_error.dart';

class SyncApi {

  final Dio _dio;

  final Serializers _serializers;

  const SyncApi(this._dio, this._serializers);

  /// Full state of a household
  /// Returns the current state of the household and the cursor to use for the next sync. A device calls it on first use of a household and after a 422 &#x60;invalid_cursor&#x60;. The rows and the cursor are read in one transaction under the same household lock as sync, so the cursor matches the rows exactly and no change is missed or seen twice.  Contents: places that are not deleted, all products, all product aliases and **only the items that are not closed** (&#x60;closed: false&#x60;). Closed items stay on the server for statistics but are never part of a snapshot; devices learn about items that become closed through &#x60;POST /households/{householdId}/sync&#x60;. 
  ///
  /// Parameters:
  /// * [householdId] - Household id. Non-members and deleted households both receive 404.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Snapshot] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Snapshot>> getSnapshot({ 
    required String householdId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/households/{householdId}/snapshot'.replaceAll('{' r'householdId' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, householdId, const FullType(String)).toString()),);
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

    Snapshot? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(Snapshot),
      ) as Snapshot;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Snapshot>(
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

  /// Send queued operations and receive changes
  /// The device sends the operations queued since the last sync (at most 500, in the order they were made) and the cursor it last received; the server applies them and returns one result per operation, in the same order, plus every change after that cursor. A request with no operations only pulls changes.  Processing: 1. Not a member, or household deleted: 404. 2. Only the envelope is validated for the whole request: &#x60;cursor&#x60;, at most 500    &#x60;operations&#x60;, and for each operation a uuid &#x60;id&#x60;, a string &#x60;type&#x60; and an    &#x60;occurred_at&#x60;. If the envelope is not valid, 422 and no operation is applied. A    &#x60;cursor&#x60; greater than the household&#39;s last assigned value is 422 with    &#x60;error: invalid_cursor&#x60;; the device then reloads the snapshot. The &#x60;type&#x60; and    &#x60;data&#x60; of each operation are checked one by one in step 4, so one bad operation    never blocks the queue. 3. Syncs of the same household are applied one at a time. Operations are applied in    array order; a &#x60;rejected&#x60; result does not stop the following ones. 4. For each operation: an &#x60;id&#x60; already received for this household gives &#x60;duplicate&#x60;    with no effect, so a batch sent twice (for example after a network timeout) never    applies twice; an &#x60;id&#x60; already used in another household gives &#x60;rejected&#x60;    &#x60;id_conflict&#x60;. An unknown &#x60;type&#x60; gives &#x60;rejected&#x60; &#x60;unsupported_operation&#x60;, and    &#x60;data&#x60; that does not match the schema of its type (&#x60;PlaceCreateOperation&#x60; ...    &#x60;ItemUpdateOperation&#x60;) gives &#x60;rejected&#x60; &#x60;invalid_data&#x60;; both are recorded like    other rejections. Every &#x60;product_id&#x60; in &#x60;data&#x60; that is the &#x60;old_product_id&#x60; of a    product alias is replaced by the alias&#39;s &#x60;product_id&#x60;. Then the rule of the type    applies (below). &#x60;occurred_at&#x60; is informative only and never decides the order. 5. &#x60;changes&#x60; holds the current state of every row changed after the request&#39;s    &#x60;cursor&#x60;, including the effects of this request: places that are not deleted,    products, items (closed ones too, with &#x60;closed: true&#x60;, so devices can drop them),    product aliases, and the ids of deleted places in &#x60;deleted.places&#x60;. 6. &#x60;cursor&#x60; is the household&#39;s last assigned value after the request.  Identical items: items of the same product (after aliases), place, &#x60;expiry_date&#x60;, &#x60;expiry_month_only&#x60; and &#x60;counts_pieces&#x60;, not opened and not closed. Devices show them as one row and turn an action on the row into operations on single items, oldest first. Two devices can then both take from the same oldest item, so the server spills over: when the item of a consume, discard, remove, open or move is closed or has fewer packages than asked, the rest is taken from its identical items, oldest first (&#x60;created_at&#x60;, then &#x60;id&#x60;). An opened item has no identical items.  Rules per type (the item is the one with &#x60;id &#x3D; data.item_id&#x60; in this household; if it does not exist the result is &#x60;rejected&#x60; &#x60;unknown_item&#x60;; any other operation than &#x60;item.add&#x60; on a closed item with no identical items left is &#x60;rejected&#x60; &#x60;item_closed&#x60;): - &#x60;item.add&#x60;: if the item exists, adds &#x60;count&#x60; to it and reopens it if it was closed   (additions are never lost); &#x60;rejected&#x60; &#x60;item_opened&#x60; if it is an opened item. If it   does not exist, creates it (unknown product or place: &#x60;unknown_product&#x60;,   &#x60;unknown_place&#x60;). A deleted place is restored (&#x60;applied&#x60;, &#x60;place_restored&#x60;). - &#x60;item.consume&#x60;, &#x60;item.discard&#x60;, &#x60;item.remove&#x60;: remove &#x60;count&#x60; packages from the   item, then from its identical items (spill-over); &#x60;applied&#x60; when all were taken,   &#x60;reduced&#x60; &#x60;insufficient_count&#x60; only if the item and its identical items together   had fewer. Counts never go below zero; an item at zero is closed. The three types   differ only for statistics (eaten, wasted, entered by mistake). - &#x60;item.open&#x60;: takes one package (or piece) from the item (or, if it is closed, from its   oldest identical item) into a new opened item &#x60;new_item_id&#x60; with &#x60;count: 1&#x60;, which   copies &#x60;counts_pieces&#x60; (&#x60;already_opened&#x60;, &#x60;id_conflict&#x60;); a given &#x60;opened_shelf_life_days&#x60; also becomes   the product&#39;s last used value. - &#x60;item.move&#x60;: moves &#x60;count&#x60; packages, with the same spill-over, to &#x60;place_id&#x60;, into   the identical item &#x60;target_item_id&#x60; if it exists (&#x60;target_mismatch&#x60; otherwise, also   when its &#x60;counts_pieces&#x60; differs) or into a new item with that id, which copies   &#x60;counts_pieces&#x60; (&#x60;same_place&#x60;, &#x60;unknown_place&#x60;, &#x60;place_deleted&#x60;,   &#x60;insufficient_count&#x60;). - &#x60;item.split&#x60;: turns an item that counts packages into one that counts pieces of   &#x60;data.units_per_package&#x60; each, trusting the value sent. An item that is not opened is   split in place (&#x60;count&#x60; x &#x60;units_per_package&#x60;, &#x60;counts_pieces&#x60; true; &#x60;new_item_id&#x60;   is not used). An opened item stays one opened piece and a new item &#x60;new_item_id&#x60;   gets the other &#x60;units_per_package - 1&#x60; unopened pieces, with the same product, place   and expiry and &#x60;created_at&#x60; set to the time the operation is applied (&#x60;id_conflict&#x60;).   &#x60;already_split&#x60; if the item already counts pieces; &#x60;item_closed&#x60; if it is closed,   with no spill-over to identical items. The pieces after the split are &#x60;count&#x60; x   &#x60;units_per_package&#x60;, or &#x60;units_per_package&#x60; for an opened item. - &#x60;item.update&#x60;, &#x60;product.update&#x60;, &#x60;place.update&#x60;: write only the fields present; the   last one received by the server wins, field by field. &#x60;item.update&#x60; never changes   count, place or product; opening fields need an opened item (&#x60;not_opened&#x60;) and   &#x60;opened_on&#x60; cannot become null (&#x60;opened_on_required&#x60;). - &#x60;product.create&#x60;: the barcode is normalized to EAN-13; a code that is not valid,   or an in-store or restricted-circulation code, is &#x60;invalid_barcode&#x60; (the device   creates such products without a barcode). If the household already has a product with   the same barcode, the two are merged: a product alias is created and the result is   &#x60;applied&#x60; &#x60;merged&#x60;. &#x60;barcode&#x60; and &#x60;name&#x60; cannot both be null (&#x60;invalid_data&#x60;).   &#x60;product.update&#x60; also rejects a barcode used by another product (&#x60;barcode_in_use&#x60;). - &#x60;place.create&#x60;, &#x60;place.delete&#x60;: a place with items that are not closed cannot be   deleted (&#x60;place_not_empty&#x60;); deleting a deleted place is &#x60;applied&#x60; with no effect.  Each &#x60;data&#x60; schema (&#x60;PlaceCreateData&#x60; ... &#x60;ItemUpdateData&#x60;) describes its rule and reason codes, and &#x60;OperationReason&#x60; lists every code; executable cases are in &#x60;api/fixtures/sync/&#x60;. 
  ///
  /// Parameters:
  /// * [householdId] - Household id. Non-members and deleted households both receive 404.
  /// * [syncRequest] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [SyncResponse] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<SyncResponse>> syncHousehold({ 
    required String householdId,
    required SyncRequest syncRequest,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/households/{householdId}/sync'.replaceAll('{' r'householdId' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, householdId, const FullType(String)).toString()),);
    final _options = Options(
      method: r'POST',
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
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(SyncRequest);
      _bodyData = _serializers.serialize(syncRequest, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    SyncResponse? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(SyncResponse),
      ) as SyncResponse;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<SyncResponse>(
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
