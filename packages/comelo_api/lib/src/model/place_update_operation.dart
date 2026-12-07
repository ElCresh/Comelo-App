//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/place_update_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_update_operation.g.dart';

/// Renames, retypes or reorders a place.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class PlaceUpdateOperation implements Built<PlaceUpdateOperation, PlaceUpdateOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  PlaceUpdateOperationTypeEnum get type;
  // enum typeEnum {  place.update,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  PlaceUpdateData get data;

  PlaceUpdateOperation._();

  factory PlaceUpdateOperation([void updates(PlaceUpdateOperationBuilder b)]) = _$PlaceUpdateOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceUpdateOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceUpdateOperation> get serializer => _$PlaceUpdateOperationSerializer();
}

class _$PlaceUpdateOperationSerializer implements PrimitiveSerializer<PlaceUpdateOperation> {
  @override
  final Iterable<Type> types = const [PlaceUpdateOperation, _$PlaceUpdateOperation];

  @override
  final String wireName = r'PlaceUpdateOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceUpdateOperation object, {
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
      specifiedType: const FullType(PlaceUpdateOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(PlaceUpdateData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceUpdateOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlaceUpdateOperationBuilder result,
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
            specifiedType: const FullType(PlaceUpdateOperationTypeEnum),
          ) as PlaceUpdateOperationTypeEnum;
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
            specifiedType: const FullType(PlaceUpdateData),
          ) as PlaceUpdateData;
          result.data.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlaceUpdateOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceUpdateOperationBuilder();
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


class PlaceUpdateOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'place.update')
  static const PlaceUpdateOperationTypeEnum placePeriodUpdate = _$placeUpdateOperationTypeEnum_placePeriodUpdate;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const PlaceUpdateOperationTypeEnum unknownDefaultOpenApi = _$placeUpdateOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<PlaceUpdateOperationTypeEnum> get serializer => _$placeUpdateOperationTypeEnumSerializer;

  const PlaceUpdateOperationTypeEnum._(String name): super(name);

  static BuiltSet<PlaceUpdateOperationTypeEnum> get values => _$placeUpdateOperationTypeEnumValues;
  static PlaceUpdateOperationTypeEnum valueOf(String name) => _$placeUpdateOperationTypeEnumValueOf(name);
}

