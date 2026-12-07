//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/operation_result.dart';
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/sync_changes.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_response.g.dart';

/// The device drops every operation that has a result from its queue, applies `changes` to its local copy and stores `cursor`. It then re-applies on top of that state the operations still in its queue, including those made while the request was in flight, so the local view keeps them until they are sent. 
///
/// Properties:
/// * [results] - One result per operation of the request, in the same order.
/// * [changes] 
/// * [cursor] - Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received. 
@BuiltValue()
abstract class SyncResponse implements Built<SyncResponse, SyncResponseBuilder> {
  /// One result per operation of the request, in the same order.
  @BuiltValueField(wireName: r'results')
  BuiltList<OperationResult> get results;

  @BuiltValueField(wireName: r'changes')
  SyncChanges get changes;

  /// Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received. 
  @BuiltValueField(wireName: r'cursor')
  int get cursor;

  SyncResponse._();

  factory SyncResponse([void updates(SyncResponseBuilder b)]) = _$SyncResponse;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncResponse> get serializer => _$SyncResponseSerializer();
}

class _$SyncResponseSerializer implements PrimitiveSerializer<SyncResponse> {
  @override
  final Iterable<Type> types = const [SyncResponse, _$SyncResponse];

  @override
  final String wireName = r'SyncResponse';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'results';
    yield serializers.serialize(
      object.results,
      specifiedType: const FullType(BuiltList, [FullType(OperationResult)]),
    );
    yield r'changes';
    yield serializers.serialize(
      object.changes,
      specifiedType: const FullType(SyncChanges),
    );
    yield r'cursor';
    yield serializers.serialize(
      object.cursor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncResponse object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SyncResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'results':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OperationResult)]),
          ) as BuiltList<OperationResult>;
          result.results.replace(valueDes);
          break;
        case r'changes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SyncChanges),
          ) as SyncChanges;
          result.changes.replace(valueDes);
          break;
        case r'cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cursor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncResponse deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncResponseBuilder();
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


