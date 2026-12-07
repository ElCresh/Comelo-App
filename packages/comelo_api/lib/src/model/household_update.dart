//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'household_update.g.dart';

/// HouseholdUpdate
///
/// Properties:
/// * [name] 
@BuiltValue()
abstract class HouseholdUpdate implements Built<HouseholdUpdate, HouseholdUpdateBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  HouseholdUpdate._();

  factory HouseholdUpdate([void updates(HouseholdUpdateBuilder b)]) = _$HouseholdUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HouseholdUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HouseholdUpdate> get serializer => _$HouseholdUpdateSerializer();
}

class _$HouseholdUpdateSerializer implements PrimitiveSerializer<HouseholdUpdate> {
  @override
  final Iterable<Type> types = const [HouseholdUpdate, _$HouseholdUpdate];

  @override
  final String wireName = r'HouseholdUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HouseholdUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HouseholdUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HouseholdUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HouseholdUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HouseholdUpdateBuilder();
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


