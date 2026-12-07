//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/place_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_update_data.g.dart';

/// Writes the fields present. `unknown_place` if the place does not exist, `place_deleted` if it was deleted. 
///
/// Properties:
/// * [placeId] 
/// * [name] 
/// * [type] 
/// * [position] 
@BuiltValue()
abstract class PlaceUpdateData implements Built<PlaceUpdateData, PlaceUpdateDataBuilder> {
  @BuiltValueField(wireName: r'place_id')
  String get placeId;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'type')
  PlaceType? get type;
  // enum typeEnum {  fridge,  freezer,  pantry,  other,  };

  @BuiltValueField(wireName: r'position')
  int? get position;

  PlaceUpdateData._();

  factory PlaceUpdateData([void updates(PlaceUpdateDataBuilder b)]) = _$PlaceUpdateData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceUpdateDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceUpdateData> get serializer => _$PlaceUpdateDataSerializer();
}

class _$PlaceUpdateDataSerializer implements PrimitiveSerializer<PlaceUpdateData> {
  @override
  final Iterable<Type> types = const [PlaceUpdateData, _$PlaceUpdateData];

  @override
  final String wireName = r'PlaceUpdateData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceUpdateData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'place_id';
    yield serializers.serialize(
      object.placeId,
      specifiedType: const FullType(String),
    );
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.type != null) {
      yield r'type';
      yield serializers.serialize(
        object.type,
        specifiedType: const FullType(PlaceType),
      );
    }
    if (object.position != null) {
      yield r'position';
      yield serializers.serialize(
        object.position,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceUpdateData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlaceUpdateDataBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'place_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.placeId = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(PlaceType),
          ) as PlaceType?;
          if (valueDes == null) continue;
          result.type = valueDes;
          break;
        case r'position':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.position = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlaceUpdateData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceUpdateDataBuilder();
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


