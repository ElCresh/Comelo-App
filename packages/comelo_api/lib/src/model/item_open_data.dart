//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_open_data.g.dart';

/// Takes one package from the item into a new opened item `new_item_id` with `count` 1 and the same product, place, expiry and `counts_pieces`. If the item is closed, the package comes from its oldest identical item (by `created_at`, then `id`); `item_closed` (no opened item is created) only if there is none. `already_opened`, `id_conflict`. Without `opened_shelf_life_days` the product's last used value applies; with it, it also becomes the product's last used value. 
///
/// Properties:
/// * [itemId] 
/// * [newItemId] 
/// * [openedOn] 
/// * [openedShelfLifeDays] 
@BuiltValue()
abstract class ItemOpenData implements Built<ItemOpenData, ItemOpenDataBuilder> {
  @BuiltValueField(wireName: r'item_id')
  String get itemId;

  @BuiltValueField(wireName: r'new_item_id')
  String get newItemId;

  @BuiltValueField(wireName: r'opened_on')
  Date get openedOn;

  @BuiltValueField(wireName: r'opened_shelf_life_days')
  int? get openedShelfLifeDays;

  ItemOpenData._();

  factory ItemOpenData([void updates(ItemOpenDataBuilder b)]) = _$ItemOpenData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemOpenDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemOpenData> get serializer => _$ItemOpenDataSerializer();
}

class _$ItemOpenDataSerializer implements PrimitiveSerializer<ItemOpenData> {
  @override
  final Iterable<Type> types = const [ItemOpenData, _$ItemOpenData];

  @override
  final String wireName = r'ItemOpenData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemOpenData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'item_id';
    yield serializers.serialize(
      object.itemId,
      specifiedType: const FullType(String),
    );
    yield r'new_item_id';
    yield serializers.serialize(
      object.newItemId,
      specifiedType: const FullType(String),
    );
    yield r'opened_on';
    yield serializers.serialize(
      object.openedOn,
      specifiedType: const FullType(Date),
    );
    if (object.openedShelfLifeDays != null) {
      yield r'opened_shelf_life_days';
      yield serializers.serialize(
        object.openedShelfLifeDays,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemOpenData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemOpenDataBuilder result,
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
        case r'new_item_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.newItemId = valueDes;
          break;
        case r'opened_on':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.openedOn = valueDes;
          break;
        case r'opened_shelf_life_days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.openedShelfLifeDays = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemOpenData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemOpenDataBuilder();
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


