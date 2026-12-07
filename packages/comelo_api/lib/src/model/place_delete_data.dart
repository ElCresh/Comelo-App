//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'place_delete_data.g.dart';

/// `unknown_place` if the place does not exist; `place_not_empty` if it still has items that are not closed (the place stays); `applied` with no effect if already deleted. 
///
/// Properties:
/// * [placeId] 
@BuiltValue()
abstract class PlaceDeleteData implements Built<PlaceDeleteData, PlaceDeleteDataBuilder> {
  @BuiltValueField(wireName: r'place_id')
  String get placeId;

  PlaceDeleteData._();

  factory PlaceDeleteData([void updates(PlaceDeleteDataBuilder b)]) = _$PlaceDeleteData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PlaceDeleteDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PlaceDeleteData> get serializer => _$PlaceDeleteDataSerializer();
}

class _$PlaceDeleteDataSerializer implements PrimitiveSerializer<PlaceDeleteData> {
  @override
  final Iterable<Type> types = const [PlaceDeleteData, _$PlaceDeleteData];

  @override
  final String wireName = r'PlaceDeleteData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PlaceDeleteData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'place_id';
    yield serializers.serialize(
      object.placeId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    PlaceDeleteData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PlaceDeleteDataBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PlaceDeleteData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PlaceDeleteDataBuilder();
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


