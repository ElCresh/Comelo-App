//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_add_data.g.dart';

/// If the item exists (and is not opened: `item_opened`), `count` is added and a closed item is reopened; the other fields of `data` are ignored. Otherwise the item is created (`unknown_product`, `unknown_place`, `id_conflict`); a deleted place is restored (`place_restored`). With `expiry_month_only`, `expiry_date` is stored as the first day of its month. 
///
/// Properties:
/// * [itemId] 
/// * [productId] 
/// * [placeId] 
/// * [count] 
/// * [expiryDate] 
/// * [expiryMonthOnly] 
@BuiltValue()
abstract class ItemAddData implements Built<ItemAddData, ItemAddDataBuilder> {
  @BuiltValueField(wireName: r'item_id')
  String get itemId;

  @BuiltValueField(wireName: r'product_id')
  String get productId;

  @BuiltValueField(wireName: r'place_id')
  String get placeId;

  @BuiltValueField(wireName: r'count')
  int get count;

  @BuiltValueField(wireName: r'expiry_date')
  Date? get expiryDate;

  @BuiltValueField(wireName: r'expiry_month_only')
  bool? get expiryMonthOnly;

  ItemAddData._();

  factory ItemAddData([void updates(ItemAddDataBuilder b)]) = _$ItemAddData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemAddDataBuilder b) => b
      ..expiryMonthOnly = false;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemAddData> get serializer => _$ItemAddDataSerializer();
}

class _$ItemAddDataSerializer implements PrimitiveSerializer<ItemAddData> {
  @override
  final Iterable<Type> types = const [ItemAddData, _$ItemAddData];

  @override
  final String wireName = r'ItemAddData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemAddData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'item_id';
    yield serializers.serialize(
      object.itemId,
      specifiedType: const FullType(String),
    );
    yield r'product_id';
    yield serializers.serialize(
      object.productId,
      specifiedType: const FullType(String),
    );
    yield r'place_id';
    yield serializers.serialize(
      object.placeId,
      specifiedType: const FullType(String),
    );
    yield r'count';
    yield serializers.serialize(
      object.count,
      specifiedType: const FullType(int),
    );
    if (object.expiryDate != null) {
      yield r'expiry_date';
      yield serializers.serialize(
        object.expiryDate,
        specifiedType: const FullType.nullable(Date),
      );
    }
    if (object.expiryMonthOnly != null) {
      yield r'expiry_month_only';
      yield serializers.serialize(
        object.expiryMonthOnly,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemAddData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemAddDataBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'item_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.itemId = valueDes;
          break;
        case r'product_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.productId = valueDes;
          break;
        case r'place_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.placeId = valueDes;
          break;
        case r'count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.count = valueDes;
          break;
        case r'expiry_date':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.expiryDate = valueDes;
          break;
        case r'expiry_month_only':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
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
  ItemAddData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemAddDataBuilder();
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


