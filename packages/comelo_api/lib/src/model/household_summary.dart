//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/role.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'household_summary.g.dart';

/// A household from the point of view of the signed-in person.
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [role] 
/// * [notificationsMuted] - The signed-in person's own setting for this household.
/// * [memberCount] 
@BuiltValue()
abstract class HouseholdSummary implements Built<HouseholdSummary, HouseholdSummaryBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'role')
  Role get role;
  // enum roleEnum {  owner,  member,  };

  /// The signed-in person's own setting for this household.
  @BuiltValueField(wireName: r'notifications_muted')
  bool get notificationsMuted;

  @BuiltValueField(wireName: r'member_count')
  int get memberCount;

  HouseholdSummary._();

  factory HouseholdSummary([void updates(HouseholdSummaryBuilder b)]) = _$HouseholdSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(HouseholdSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<HouseholdSummary> get serializer => _$HouseholdSummarySerializer();
}

class _$HouseholdSummarySerializer implements PrimitiveSerializer<HouseholdSummary> {
  @override
  final Iterable<Type> types = const [HouseholdSummary, _$HouseholdSummary];

  @override
  final String wireName = r'HouseholdSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    HouseholdSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'role';
    yield serializers.serialize(
      object.role,
      specifiedType: const FullType(Role),
    );
    yield r'notifications_muted';
    yield serializers.serialize(
      object.notificationsMuted,
      specifiedType: const FullType(bool),
    );
    yield r'member_count';
    yield serializers.serialize(
      object.memberCount,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    HouseholdSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required HouseholdSummaryBuilder result,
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
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Role),
          ) as Role;
          result.role = valueDes;
          break;
        case r'notifications_muted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.notificationsMuted = valueDes;
          break;
        case r'member_count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.memberCount = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  HouseholdSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = HouseholdSummaryBuilder();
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


