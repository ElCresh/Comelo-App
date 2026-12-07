//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/item_add_data.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_add_operation.g.dart';

/// Adds packages to an item, creating it if it does not exist.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ItemAddOperation implements Built<ItemAddOperation, ItemAddOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ItemAddOperationTypeEnum get type;
  // enum typeEnum {  item.add,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ItemAddData get data;

  ItemAddOperation._();

  factory ItemAddOperation([void updates(ItemAddOperationBuilder b)]) = _$ItemAddOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemAddOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemAddOperation> get serializer => _$ItemAddOperationSerializer();
}

class _$ItemAddOperationSerializer implements PrimitiveSerializer<ItemAddOperation> {
  @override
  final Iterable<Type> types = const [ItemAddOperation, _$ItemAddOperation];

  @override
  final String wireName = r'ItemAddOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemAddOperation object, {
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
      specifiedType: const FullType(ItemAddOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(ItemAddData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemAddOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemAddOperationBuilder result,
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
            specifiedType: const FullType(ItemAddOperationTypeEnum),
          ) as ItemAddOperationTypeEnum;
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
            specifiedType: const FullType(ItemAddData),
          ) as ItemAddData;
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
  ItemAddOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemAddOperationBuilder();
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


class ItemAddOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'item.add')
  static const ItemAddOperationTypeEnum itemPeriodAdd = _$itemAddOperationTypeEnum_itemPeriodAdd;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ItemAddOperationTypeEnum unknownDefaultOpenApi = _$itemAddOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ItemAddOperationTypeEnum> get serializer => _$itemAddOperationTypeEnumSerializer;

  const ItemAddOperationTypeEnum._(String name): super(name);

  static BuiltSet<ItemAddOperationTypeEnum> get values => _$itemAddOperationTypeEnumValues;
  static ItemAddOperationTypeEnum valueOf(String name) => _$itemAddOperationTypeEnumValueOf(name);
}

