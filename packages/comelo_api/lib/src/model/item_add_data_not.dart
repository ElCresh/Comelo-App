//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_add_data_not.g.dart';

/// A month-only expiry needs a date.
///
/// Properties:
/// * [expiryMonthOnly] 
@BuiltValue()
abstract class ItemAddDataNot implements Built<ItemAddDataNot, ItemAddDataNotBuilder> {
  @BuiltValueField(wireName: r'expiry_month_only')
  JsonObject? get expiryMonthOnly;

  ItemAddDataNot._();

  factory ItemAddDataNot([void updates(ItemAddDataNotBuilder b)]) = _$ItemAddDataNot;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemAddDataNotBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemAddDataNot> get serializer => _$ItemAddDataNotSerializer();
}

class _$ItemAddDataNotSerializer implements PrimitiveSerializer<ItemAddDataNot> {
  @override
  final Iterable<Type> types = const [ItemAddDataNot, _$ItemAddDataNot];

  @override
  final String wireName = r'ItemAddDataNot';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemAddDataNot object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expiry_month_only';
    yield object.expiryMonthOnly == null ? null : serializers.serialize(
      object.expiryMonthOnly,
      specifiedType: const FullType.nullable(JsonObject),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemAddDataNot object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemAddDataNotBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expiry_month_only':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(JsonObject),
          ) as JsonObject?;
          if (valueDes == null) continue;
          result.expiryMonthOnly = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemAddDataNot deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemAddDataNotBuilder();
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


