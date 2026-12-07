// The sync endpoints of the server as the sync engine sees them. The
// generated client and its models are used only here.

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:comelo_api/comelo_api.dart' as gen;
import 'package:dio/dio.dart';

import '../../api/api_error.dart';
import '../../data/pantry_store.dart';
import '../rules/state.dart';

abstract interface class SyncApi {
  /// The state of a household (`getSnapshot`). Throws an [ApiFailure].
  Future<({SyncState state, int cursor})> snapshot(String householdId);

  /// Sends [operations] with the last [cursor] received (`syncHousehold`).
  /// Throws an [ApiFailure]; `invalid_cursor` is a [ValidationFailure].
  Future<
    ({List<OperationOutcome> results, SyncChangesData changes, int cursor})
  >
  sync(String householdId, int cursor, List<PendingOperation> operations);
}

/// [SyncApi] over the client generated from the contract.
class GeneratedSyncApi implements SyncApi {
  GeneratedSyncApi(this._api);

  final gen.ComeloApi _api;

  @override
  Future<({SyncState state, int cursor})> snapshot(String householdId) async {
    final response = await _call(
      () => _api.getSyncApi().getSnapshot(householdId: householdId),
    );
    final snapshot = _required(response.data);
    final json = _json(snapshot, gen.Snapshot);
    return (
      state: SyncState(
        places: _rows(json['places'], PlaceRow.fromJson),
        products: _rows(json['products'], ProductRow.fromJson),
        items: _rows(json['items'], ItemRow.fromJson),
        productAliases: _rows(
          json['product_aliases'],
          ProductAliasRow.fromJson,
        ),
      ),
      cursor: snapshot.cursor,
    );
  }

  @override
  Future<
    ({List<OperationOutcome> results, SyncChangesData changes, int cursor})
  >
  sync(
    String householdId,
    int cursor,
    List<PendingOperation> operations,
  ) async {
    final request = gen.SyncRequest(
      (b) => b
        ..cursor = cursor
        ..operations.addAll([
          for (final op in operations)
            gen.OperationEnvelope(
              (o) => o
                ..id = op.id
                ..type = op.type
                ..occurredAt = DateTime.parse(op.occurredAt).toUtc()
                ..data = JsonObject(op.data),
            ),
        ]),
    );
    final response = await _call(
      () => _api.getSyncApi().syncHousehold(
        householdId: householdId,
        syncRequest: request,
      ),
    );
    final body = _required(response.data);
    final json = _json(body, gen.SyncResponse);
    final changes = Map<String, Object?>.from(json['changes'] as Map);
    final deleted = Map<String, Object?>.from(changes['deleted'] as Map);
    return (
      results: _rows(json['results'], OperationOutcome.fromJson),
      changes: SyncChangesData(
        places: _rows(changes['places'], PlaceRow.fromJson),
        products: _rows(changes['products'], ProductRow.fromJson),
        items: _rows(changes['items'], ItemRow.fromJson),
        productAliases: _rows(
          changes['product_aliases'],
          ProductAliasRow.fromJson,
        ),
        deletedPlaceIds: [
          for (final id in deleted['places'] as List<Object?>) id as String,
        ],
      ),
      cursor: body.cursor,
    );
  }

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw apiFailureFrom(e);
    }
  }

  T _required<T>(T? data) {
    if (data == null) throw const ServerFailure(200, 'empty_body');
    return data;
  }

  // The generated models are turned back into the JSON of the contract,
  // which the app types read.
  Map<String, Object?> _json(Object model, Type type) =>
      Map<String, Object?>.from(
        _api.serializers.serialize(model, specifiedType: FullType(type)) as Map,
      );

  static List<T> _rows<T>(
    Object? json,
    T Function(Map<String, Object?>) fromJson,
  ) => [
    for (final row in json as List<Object?>)
      fromJson(Map<String, Object?>.from(row as Map)),
  ];
}
