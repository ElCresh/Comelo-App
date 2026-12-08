//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_count_data.g.dart';

/// Data of `item.consume`, `item.discard` and `item.remove`. Removes `count` packages from the item and, if it is closed or has fewer, the rest from its identical items (same product, place, expiry and `counts_pieces`, not opened, not closed), oldest first by `created_at` then `id`. `applied` when all were taken; `reduced` `insufficient_count` only if the whole group had fewer; `item_closed` if the item is closed and has no identical items left. An item that reaches zero is closed. 
///
/// Properties:
/// * [itemId] 
/// * [count] - Explicit number of packages; \"all\" is translated by the device into the count it sees.
@BuiltValue()
abstract class ItemCountData implements Built<ItemCountData, ItemCountDataBuilder> {
  @BuiltValueField(wireName: r'item_id')
  String get itemId;

  /// Explicit number of packages; \"all\" is translated by the device into the count it sees.
  @BuiltValueField(wireName: r'count')
  int get count;

  ItemCountData._();

  factory ItemCountData([void updates(ItemCountDataBuilder b)]) = _$ItemCountData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemCountDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemCountData> get serializer => _$ItemCountDataSerializer();
}

class _$ItemCountDataSerializer implements PrimitiveSerializer<ItemCountData> {
  @override
  final Iterable<Type> types = const [ItemCountData, _$ItemCountData];

  @override
  final String wireName = r'ItemCountData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemCountData object, {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemCountData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemCountDataBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemCountData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemCountDataBuilder();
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


