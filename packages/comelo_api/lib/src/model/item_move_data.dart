//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_move_data.g.dart';

/// Moves `count` packages to `place_id`, taken from the item and, if it is closed or has fewer, from its identical items, oldest first (`reduced` `insufficient_count` only if the whole group had fewer; `item_closed` if it is closed with no identical items left). If `target_item_id` exists it must be identical to the source in the destination place (same product, expiry and `counts_pieces`, both not opened), otherwise `target_mismatch`; it is incremented and reopened if closed. Otherwise it is created with the source's fields, opening and `counts_pieces` included. `unknown_place`, `place_deleted`, `same_place`, `item_closed`, `id_conflict`. 
///
/// Properties:
/// * [itemId] 
/// * [count] 
/// * [placeId] - Destination place.
/// * [targetItemId] - Identical item in the destination, or the id of the item to create there.
@BuiltValue()
abstract class ItemMoveData implements Built<ItemMoveData, ItemMoveDataBuilder> {
  @BuiltValueField(wireName: r'item_id')
  String get itemId;

  @BuiltValueField(wireName: r'count')
  int get count;

  /// Destination place.
  @BuiltValueField(wireName: r'place_id')
  String get placeId;

  /// Identical item in the destination, or the id of the item to create there.
  @BuiltValueField(wireName: r'target_item_id')
  String get targetItemId;

  ItemMoveData._();

  factory ItemMoveData([void updates(ItemMoveDataBuilder b)]) = _$ItemMoveData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemMoveDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemMoveData> get serializer => _$ItemMoveDataSerializer();
}

class _$ItemMoveDataSerializer implements PrimitiveSerializer<ItemMoveData> {
  @override
  final Iterable<Type> types = const [ItemMoveData, _$ItemMoveData];

  @override
  final String wireName = r'ItemMoveData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemMoveData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'item_id';
    yield serializers.serialize(
      object.itemId,
      specifiedType: const FullType(String),
    );
    yield r'count';
    yield serializers.serialize(
      object.count,
      specifiedType: const FullType(int),
    );
    yield r'place_id';
    yield serializers.serialize(
      object.placeId,
      specifiedType: const FullType(String),
    );
    yield r'target_item_id';
    yield serializers.serialize(
      object.targetItemId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemMoveData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemMoveDataBuilder result,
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
        case r'count':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.count = valueDes;
          break;
        case r'place_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.placeId = valueDes;
          break;
        case r'target_item_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.targetItemId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemMoveData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemMoveDataBuilder();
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


