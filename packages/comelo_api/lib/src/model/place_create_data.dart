//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/place_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_create_data.g.dart';

/// Rejected with `id_conflict` if the id is already used, in any household.
///
/// Properties:
/// * [placeId] 
/// * [name] 
/// * [type] 
/// * [position] 
@BuiltValue()
abstract class PlaceCreateData implements Built<PlaceCreateData, PlaceCreateDataBuilder> {
  @BuiltValueField(wireName: r'place_id')
  String get placeId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'type')
  PlaceType get type;
  // enum typeEnum {  fridge,  freezer,  pantry,  other,  };

  @BuiltValueField(wireName: r'position')
  int get position;

  PlaceCreateData._();

  factory PlaceCreateData([void updates(PlaceCreateDataBuilder b)]) = _$PlaceCreateData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceCreateDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceCreateData> get serializer => _$PlaceCreateDataSerializer();
}

class _$PlaceCreateDataSerializer implements PrimitiveSerializer<PlaceCreateData> {
  @override
  final Iterable<Type> types = const [PlaceCreateData, _$PlaceCreateData];

  @override
  final String wireName = r'PlaceCreateData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceCreateData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'place_id';
    yield serializers.serialize(
      object.placeId,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(PlaceType),
    );
    yield r'position';
    yield serializers.serialize(
      object.position,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceCreateData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlaceCreateDataBuilder result,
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
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(PlaceType),
          ) as PlaceType;
          result.type = valueDes;
          break;
        case r'position':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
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
  PlaceCreateData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceCreateDataBuilder();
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


