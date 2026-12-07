//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_add_data_not_not.g.dart';

/// ItemAddDataNotNot
///
/// Properties:
/// * [expiryDate] 
@BuiltValue()
abstract class ItemAddDataNotNot implements Built<ItemAddDataNotNot, ItemAddDataNotNotBuilder> {
  @BuiltValueField(wireName: r'expiry_date')
  String get expiryDate;

  ItemAddDataNotNot._();

  factory ItemAddDataNotNot([void updates(ItemAddDataNotNotBuilder b)]) = _$ItemAddDataNotNot;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemAddDataNotNotBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemAddDataNotNot> get serializer => _$ItemAddDataNotNotSerializer();
}

class _$ItemAddDataNotNotSerializer implements PrimitiveSerializer<ItemAddDataNotNot> {
  @override
  final Iterable<Type> types = const [ItemAddDataNotNot, _$ItemAddDataNotNot];

  @override
  final String wireName = r'ItemAddDataNotNot';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemAddDataNotNot object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expiry_date';
    yield serializers.serialize(
      object.expiryDate,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemAddDataNotNot object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemAddDataNotNotBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expiry_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.expiryDate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemAddDataNotNot deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemAddDataNotNotBuilder();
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


