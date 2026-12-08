//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_split_data.g.dart';

/// Turns an item that counts packages into one that counts pieces of `units_per_package` each. The server trusts the `units_per_package` sent (the one the person saw) and does not compare it with the product's. `rejected` `item_closed` if the item is closed (there is no spill-over to identical items), `already_split` if it already counts pieces.  An item that is not opened is split in place, whole: it keeps its id, its `count` is multiplied by `units_per_package` and `counts_pieces` becomes true. `new_item_id` is not used.  An opened item (always `count` 1) stays one opened piece with `counts_pieces` true and the same `opened_on` and `opened_shelf_life_days`; a new item `new_item_id` is created with `units_per_package - 1` unopened pieces, `counts_pieces` true, the same product, place and expiry, and `created_at` set to the time the server applied the operation. `id_conflict` if `new_item_id` is already used.  The number of pieces after the split is `count` x `units_per_package` for an item that is not opened and `units_per_package` (1 + the new item's) for an opened one. A row of identical items is split with one `item.split` per item, all with the same `units_per_package`. 
///
/// Properties:
/// * [itemId] 
/// * [unitsPerPackage] - Pieces in one package, as the person saw it.
/// * [newItemId] - Always sent; used only to split an opened item.
@BuiltValue()
abstract class ItemSplitData implements Built<ItemSplitData, ItemSplitDataBuilder> {
  @BuiltValueField(wireName: r'item_id')
  String get itemId;

  /// Pieces in one package, as the person saw it.
  @BuiltValueField(wireName: r'units_per_package')
  int get unitsPerPackage;

  /// Always sent; used only to split an opened item.
  @BuiltValueField(wireName: r'new_item_id')
  String get newItemId;

  ItemSplitData._();

  factory ItemSplitData([void updates(ItemSplitDataBuilder b)]) = _$ItemSplitData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemSplitDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemSplitData> get serializer => _$ItemSplitDataSerializer();
}

class _$ItemSplitDataSerializer implements PrimitiveSerializer<ItemSplitData> {
  @override
  final Iterable<Type> types = const [ItemSplitData, _$ItemSplitData];

  @override
  final String wireName = r'ItemSplitData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemSplitData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'item_id';
    yield serializers.serialize(
      object.itemId,
      specifiedType: const FullType(String),
    );
    yield r'units_per_package';
    yield serializers.serialize(
      object.unitsPerPackage,
      specifiedType: const FullType(int),
    );
    yield r'new_item_id';
    yield serializers.serialize(
      object.newItemId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemSplitData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemSplitDataBuilder result,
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
        case r'units_per_package':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.unitsPerPackage = valueDes;
          break;
        case r'new_item_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.newItemId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemSplitData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemSplitDataBuilder();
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


