//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/operation_reason.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'operation_result.g.dart';

/// Result of one operation. `duplicate` means the operation was already received for this household and nothing happened again. After any result the device drops the operation from its queue and takes the state in `changes` as true. 
///
/// Properties:
/// * [operationId] 
/// * [status] 
/// * [reason] 
@BuiltValue()
abstract class OperationResult implements Built<OperationResult, OperationResultBuilder> {
  @BuiltValueField(wireName: r'operation_id')
  String get operationId;

  @BuiltValueField(wireName: r'status')
  OperationResultStatusEnum get status;
  // enum statusEnum {  applied,  reduced,  rejected,  duplicate,  };

  @BuiltValueField(wireName: r'reason')
  OperationReason? get reason;
  // enum reasonEnum {  insufficient_count,  merged,  place_restored,  unknown_item,  unknown_product,  unknown_place,  item_closed,  item_opened,  already_opened,  already_split,  not_opened,  opened_on_required,  same_place,  target_mismatch,  place_deleted,  place_not_empty,  id_conflict,  invalid_barcode,  barcode_in_use,  invalid_data,  unsupported_operation,  };

  OperationResult._();

  factory OperationResult([void updates(OperationResultBuilder b)]) = _$OperationResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OperationResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OperationResult> get serializer => _$OperationResultSerializer();
}

class _$OperationResultSerializer implements PrimitiveSerializer<OperationResult> {
  @override
  final Iterable<Type> types = const [OperationResult, _$OperationResult];

  @override
  final String wireName = r'OperationResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OperationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'operation_id';
    yield serializers.serialize(
      object.operationId,
      specifiedType: const FullType(String),
    );
    yield r'status';
    yield serializers.serialize(
      object.status,
      specifiedType: const FullType(OperationResultStatusEnum),
    );
    if (object.reason != null) {
      yield r'reason';
      yield serializers.serialize(
        object.reason,
        specifiedType: const FullType(OperationReason),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OperationResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OperationResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'operation_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.operationId = valueDes;
          break;
        case r'status':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OperationResultStatusEnum),
          ) as OperationResultStatusEnum;
          result.status = valueDes;
          break;
        case r'reason':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OperationReason),
          ) as OperationReason?;
          if (valueDes == null) continue;
          result.reason = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OperationResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OperationResultBuilder();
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


class OperationResultStatusEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'applied')
  static const OperationResultStatusEnum applied = _$operationResultStatusEnum_applied;
  @BuiltValueEnumConst(wireName: r'reduced')
  static const OperationResultStatusEnum reduced = _$operationResultStatusEnum_reduced;
  @BuiltValueEnumConst(wireName: r'rejected')
  static const OperationResultStatusEnum rejected = _$operationResultStatusEnum_rejected;
  @BuiltValueEnumConst(wireName: r'duplicate')
  static const OperationResultStatusEnum duplicate = _$operationResultStatusEnum_duplicate;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const OperationResultStatusEnum unknownDefaultOpenApi = _$operationResultStatusEnum_unknownDefaultOpenApi;

  static Serializer<OperationResultStatusEnum> get serializer => _$operationResultStatusEnumSerializer;

  const OperationResultStatusEnum._(String name): super(name);

  static BuiltSet<OperationResultStatusEnum> get values => _$operationResultStatusEnumValues;
  static OperationResultStatusEnum valueOf(String name) => _$operationResultStatusEnumValueOf(name);
}

