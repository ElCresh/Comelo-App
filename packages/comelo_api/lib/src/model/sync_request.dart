//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/operation_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_request.g.dart';

/// SyncRequest
///
/// Properties:
/// * [cursor] - Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received. 
/// * [operations] - Queued operations in the order they were made; may be empty. Each one is sent as an `Operation`; the request only checks its envelope (`OperationEnvelope`). 
@BuiltValue()
abstract class SyncRequest implements Built<SyncRequest, SyncRequestBuilder> {
  /// Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received. 
  @BuiltValueField(wireName: r'cursor')
  int get cursor;

  /// Queued operations in the order they were made; may be empty. Each one is sent as an `Operation`; the request only checks its envelope (`OperationEnvelope`). 
  @BuiltValueField(wireName: r'operations')
  BuiltList<OperationEnvelope> get operations;

  SyncRequest._();

  factory SyncRequest([void updates(SyncRequestBuilder b)]) = _$SyncRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncRequest> get serializer => _$SyncRequestSerializer();
}

class _$SyncRequestSerializer implements PrimitiveSerializer<SyncRequest> {
  @override
  final Iterable<Type> types = const [SyncRequest, _$SyncRequest];

  @override
  final String wireName = r'SyncRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'cursor';
    yield serializers.serialize(
      object.cursor,
      specifiedType: const FullType(int),
    );
    yield r'operations';
    yield serializers.serialize(
      object.operations,
      specifiedType: const FullType(BuiltList, [FullType(OperationEnvelope)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SyncRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cursor = valueDes;
          break;
        case r'operations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OperationEnvelope)]),
          ) as BuiltList<OperationEnvelope>;
          result.operations.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncRequestBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


