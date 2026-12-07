//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'operation_envelope.g.dart';

/// An operation as accepted in `SyncRequest`: only `id`, `type` and `occurred_at` are checked for the whole request. `type` and `data` are checked per operation against `Operation`: an unknown `type` is `rejected` `unsupported_operation`, `data` (or any other field) that does not match the schema of its type is `rejected` `invalid_data`. Devices always send operations that match `Operation`. 
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] - Checked per operation against the schema of `type`.
@BuiltValue()
abstract class OperationEnvelope implements Built<OperationEnvelope, OperationEnvelopeBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  String get type;

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  /// Checked per operation against the schema of `type`.
  @BuiltValueField(wireName: r'data')
  JsonObject? get data;

  OperationEnvelope._();

  factory OperationEnvelope([void updates(OperationEnvelopeBuilder b)]) = _$OperationEnvelope;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OperationEnvelopeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OperationEnvelope> get serializer => _$OperationEnvelopeSerializer();
}

class _$OperationEnvelopeSerializer implements PrimitiveSerializer<OperationEnvelope> {
  @override
  final Iterable<Type> types = const [OperationEnvelope, _$OperationEnvelope];

  @override
  final String wireName = r'OperationEnvelope';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OperationEnvelope object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(String),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.data != null) {
      yield r'data';
      yield serializers.serialize(
        object.data,
        specifiedType: const FullType.nullable(JsonObject),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OperationEnvelope object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OperationEnvelopeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.type = valueDes;
          break;
        case r'occurred_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.occurredAt = valueDes;
          break;
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(JsonObject),
          ) as JsonObject?;
          if (valueDes == null) continue;
          result.data = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OperationEnvelope deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OperationEnvelopeBuilder();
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


