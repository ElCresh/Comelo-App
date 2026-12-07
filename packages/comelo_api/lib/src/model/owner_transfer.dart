//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'owner_transfer.g.dart';

/// OwnerTransfer
///
/// Properties:
/// * [userId] - Id of an existing member of the household.
@BuiltValue()
abstract class OwnerTransfer implements Built<OwnerTransfer, OwnerTransferBuilder> {
  /// Id of an existing member of the household.
  @BuiltValueField(wireName: r'user_id')
  int get userId;

  OwnerTransfer._();

  factory OwnerTransfer([void updates(OwnerTransferBuilder b)]) = _$OwnerTransfer;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OwnerTransferBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OwnerTransfer> get serializer => _$OwnerTransferSerializer();
}

class _$OwnerTransferSerializer implements PrimitiveSerializer<OwnerTransfer> {
  @override
  final Iterable<Type> types = const [OwnerTransfer, _$OwnerTransfer];

  @override
  final String wireName = r'OwnerTransfer';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OwnerTransfer object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'user_id';
    yield serializers.serialize(
      object.userId,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OwnerTransfer object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OwnerTransferBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'user_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.userId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OwnerTransfer deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OwnerTransferBuilder();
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


