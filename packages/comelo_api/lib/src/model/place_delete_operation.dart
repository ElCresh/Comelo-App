//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/place_delete_data.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_delete_operation.g.dart';

/// Deletes a place that has no items left (all closed).
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class PlaceDeleteOperation implements Built<PlaceDeleteOperation, PlaceDeleteOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  PlaceDeleteOperationTypeEnum get type;
  // enum typeEnum {  place.delete,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  PlaceDeleteData get data;

  PlaceDeleteOperation._();

  factory PlaceDeleteOperation([void updates(PlaceDeleteOperationBuilder b)]) = _$PlaceDeleteOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceDeleteOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceDeleteOperation> get serializer => _$PlaceDeleteOperationSerializer();
}

class _$PlaceDeleteOperationSerializer implements PrimitiveSerializer<PlaceDeleteOperation> {
  @override
  final Iterable<Type> types = const [PlaceDeleteOperation, _$PlaceDeleteOperation];

  @override
  final String wireName = r'PlaceDeleteOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceDeleteOperation object, {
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
      specifiedType: const FullType(PlaceDeleteOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(PlaceDeleteData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceDeleteOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlaceDeleteOperationBuilder result,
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
            specifiedType: const FullType(PlaceDeleteOperationTypeEnum),
          ) as PlaceDeleteOperationTypeEnum;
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
            specifiedType: const FullType(PlaceDeleteData),
          ) as PlaceDeleteData;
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
  PlaceDeleteOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceDeleteOperationBuilder();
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


class PlaceDeleteOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'place.delete')
  static const PlaceDeleteOperationTypeEnum placePeriodDelete = _$placeDeleteOperationTypeEnum_placePeriodDelete;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const PlaceDeleteOperationTypeEnum unknownDefaultOpenApi = _$placeDeleteOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<PlaceDeleteOperationTypeEnum> get serializer => _$placeDeleteOperationTypeEnumSerializer;

  const PlaceDeleteOperationTypeEnum._(String name): super(name);

  static BuiltSet<PlaceDeleteOperationTypeEnum> get values => _$placeDeleteOperationTypeEnumValues;
  static PlaceDeleteOperationTypeEnum valueOf(String name) => _$placeDeleteOperationTypeEnumValueOf(name);
}

