//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/place_create_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_create_operation.g.dart';

/// Creates a place.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class PlaceCreateOperation implements Built<PlaceCreateOperation, PlaceCreateOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  PlaceCreateOperationTypeEnum get type;
  // enum typeEnum {  place.create,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  PlaceCreateData get data;

  PlaceCreateOperation._();

  factory PlaceCreateOperation([void updates(PlaceCreateOperationBuilder b)]) = _$PlaceCreateOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceCreateOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceCreateOperation> get serializer => _$PlaceCreateOperationSerializer();
}

class _$PlaceCreateOperationSerializer implements PrimitiveSerializer<PlaceCreateOperation> {
  @override
  final Iterable<Type> types = const [PlaceCreateOperation, _$PlaceCreateOperation];

  @override
  final String wireName = r'PlaceCreateOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceCreateOperation object, {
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
      specifiedType: const FullType(PlaceCreateOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(PlaceCreateData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceCreateOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlaceCreateOperationBuilder result,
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
            specifiedType: const FullType(PlaceCreateOperationTypeEnum),
          ) as PlaceCreateOperationTypeEnum;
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
            specifiedType: const FullType(PlaceCreateData),
          ) as PlaceCreateData;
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
  PlaceCreateOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceCreateOperationBuilder();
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


class PlaceCreateOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'place.create')
  static const PlaceCreateOperationTypeEnum placePeriodCreate = _$placeCreateOperationTypeEnum_placePeriodCreate;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const PlaceCreateOperationTypeEnum unknownDefaultOpenApi = _$placeCreateOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<PlaceCreateOperationTypeEnum> get serializer => _$placeCreateOperationTypeEnumSerializer;

  const PlaceCreateOperationTypeEnum._(String name): super(name);

  static BuiltSet<PlaceCreateOperationTypeEnum> get values => _$placeCreateOperationTypeEnumValues;
  static PlaceCreateOperationTypeEnum valueOf(String name) => _$placeCreateOperationTypeEnumValueOf(name);
}

