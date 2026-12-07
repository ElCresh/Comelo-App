//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/item_count_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_discard_operation.g.dart';

/// Packages thrown away (waste).
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ItemDiscardOperation implements Built<ItemDiscardOperation, ItemDiscardOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ItemDiscardOperationTypeEnum get type;
  // enum typeEnum {  item.discard,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ItemCountData get data;

  ItemDiscardOperation._();

  factory ItemDiscardOperation([void updates(ItemDiscardOperationBuilder b)]) = _$ItemDiscardOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemDiscardOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemDiscardOperation> get serializer => _$ItemDiscardOperationSerializer();
}

class _$ItemDiscardOperationSerializer implements PrimitiveSerializer<ItemDiscardOperation> {
  @override
  final Iterable<Type> types = const [ItemDiscardOperation, _$ItemDiscardOperation];

  @override
  final String wireName = r'ItemDiscardOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemDiscardOperation object, {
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
      specifiedType: const FullType(ItemDiscardOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(ItemCountData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemDiscardOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemDiscardOperationBuilder result,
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
            specifiedType: const FullType(ItemDiscardOperationTypeEnum),
          ) as ItemDiscardOperationTypeEnum;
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
            specifiedType: const FullType(ItemCountData),
          ) as ItemCountData;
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
  ItemDiscardOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemDiscardOperationBuilder();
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


class ItemDiscardOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'item.discard')
  static const ItemDiscardOperationTypeEnum itemPeriodDiscard = _$itemDiscardOperationTypeEnum_itemPeriodDiscard;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ItemDiscardOperationTypeEnum unknownDefaultOpenApi = _$itemDiscardOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ItemDiscardOperationTypeEnum> get serializer => _$itemDiscardOperationTypeEnumSerializer;

  const ItemDiscardOperationTypeEnum._(String name): super(name);

  static BuiltSet<ItemDiscardOperationTypeEnum> get values => _$itemDiscardOperationTypeEnumValues;
  static ItemDiscardOperationTypeEnum valueOf(String name) => _$itemDiscardOperationTypeEnumValueOf(name);
}

