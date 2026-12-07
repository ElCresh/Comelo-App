//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'membership_update.g.dart';

/// MembershipUpdate
///
/// Properties:
/// * [notificationsMuted] 
@BuiltValue()
abstract class MembershipUpdate implements Built<MembershipUpdate, MembershipUpdateBuilder> {
  @BuiltValueField(wireName: r'notifications_muted')
  bool get notificationsMuted;

  MembershipUpdate._();

  factory MembershipUpdate([void updates(MembershipUpdateBuilder b)]) = _$MembershipUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MembershipUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MembershipUpdate> get serializer => _$MembershipUpdateSerializer();
}

class _$MembershipUpdateSerializer implements PrimitiveSerializer<MembershipUpdate> {
  @override
  final Iterable<Type> types = const [MembershipUpdate, _$MembershipUpdate];

  @override
  final String wireName = r'MembershipUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MembershipUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'notifications_muted';
    yield serializers.serialize(
      object.notificationsMuted,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MembershipUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MembershipUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'notifications_muted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.notificationsMuted = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MembershipUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MembershipUpdateBuilder();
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


