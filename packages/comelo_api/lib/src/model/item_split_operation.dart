//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/item_split_data.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_split_operation.g.dart';

/// Splits an item that counts packages into pieces.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ItemSplitOperation implements Built<ItemSplitOperation, ItemSplitOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ItemSplitOperationTypeEnum get type;
  // enum typeEnum {  item.split,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ItemSplitData get data;

  ItemSplitOperation._();

  factory ItemSplitOperation([void updates(ItemSplitOperationBuilder b)]) = _$ItemSplitOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemSplitOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemSplitOperation> get serializer => _$ItemSplitOperationSerializer();
}

class _$ItemSplitOperationSerializer implements PrimitiveSerializer<ItemSplitOperation> {
  @override
  final Iterable<Type> types = const [ItemSplitOperation, _$ItemSplitOperation];

  @override
  final String wireName = r'ItemSplitOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemSplitOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(ItemSplitOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(ItemSplitData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemSplitOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemSplitOperationBuilder result,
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
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ItemSplitOperationTypeEnum),
          ) as ItemSplitOperationTypeEnum;
          result.type = valueDes;
          break;
        case r'occurred_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.occurredAt = valueDes;
          break;
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ItemSplitData),
          ) as ItemSplitData;
          result.data.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ItemSplitOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemSplitOperationBuilder();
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


class ItemSplitOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'item.split')
  static const ItemSplitOperationTypeEnum itemPeriodSplit = _$itemSplitOperationTypeEnum_itemPeriodSplit;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ItemSplitOperationTypeEnum unknownDefaultOpenApi = _$itemSplitOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ItemSplitOperationTypeEnum> get serializer => _$itemSplitOperationTypeEnumSerializer;

  const ItemSplitOperationTypeEnum._(String name): super(name);

  static BuiltSet<ItemSplitOperationTypeEnum> get values => _$itemSplitOperationTypeEnumValues;
  static ItemSplitOperationTypeEnum valueOf(String name) => _$itemSplitOperationTypeEnumValueOf(name);
}

