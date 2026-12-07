//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'invitation_summary.g.dart';

/// A pending invitation as listed to the owner, without the secret token.
///
/// Properties:
/// * [id] 
/// * [expiresAt] 
@BuiltValue()
abstract class InvitationSummary implements Built<InvitationSummary, InvitationSummaryBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'expires_at')
  DateTime get expiresAt;

  InvitationSummary._();

  factory InvitationSummary([void updates(InvitationSummaryBuilder b)]) = _$InvitationSummary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(InvitationSummaryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<InvitationSummary> get serializer => _$InvitationSummarySerializer();
}

class _$InvitationSummarySerializer implements PrimitiveSerializer<InvitationSummary> {
  @override
  final Iterable<Type> types = const [InvitationSummary, _$InvitationSummary];

  @override
  final String wireName = r'InvitationSummary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    InvitationSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'expires_at';
    yield serializers.serialize(
      object.expiresAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    InvitationSummary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required InvitationSummaryBuilder result,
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
        case r'expires_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.expiresAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  InvitationSummary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = InvitationSummaryBuilder();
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


