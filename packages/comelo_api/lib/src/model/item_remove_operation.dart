//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/item_count_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_remove_operation.g.dart';

/// Packages removed to correct a mistake.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ItemRemoveOperation implements Built<ItemRemoveOperation, ItemRemoveOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ItemRemoveOperationTypeEnum get type;
  // enum typeEnum {  item.remove,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ItemCountData get data;

  ItemRemoveOperation._();

  factory ItemRemoveOperation([void updates(ItemRemoveOperationBuilder b)]) = _$ItemRemoveOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemRemoveOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemRemoveOperation> get serializer => _$ItemRemoveOperationSerializer();
}

class _$ItemRemoveOperationSerializer implements PrimitiveSerializer<ItemRemoveOperation> {
  @override
  final Iterable<Type> types = const [ItemRemoveOperation, _$ItemRemoveOperation];

  @override
  final String wireName = r'ItemRemoveOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemRemoveOperation object, {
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
      specifiedType: const FullType(ItemRemoveOperationTypeEnum),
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
    ItemRemoveOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemRemoveOperationBuilder result,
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
            specifiedType: const FullType(ItemRemoveOperationTypeEnum),
          ) as ItemRemoveOperationTypeEnum;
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
  ItemRemoveOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemRemoveOperationBuilder();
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


class ItemRemoveOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'item.remove')
  static const ItemRemoveOperationTypeEnum itemPeriodRemove = _$itemRemoveOperationTypeEnum_itemPeriodRemove;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ItemRemoveOperationTypeEnum unknownDefaultOpenApi = _$itemRemoveOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ItemRemoveOperationTypeEnum> get serializer => _$itemRemoveOperationTypeEnumSerializer;

  const ItemRemoveOperationTypeEnum._(String name): super(name);

  static BuiltSet<ItemRemoveOperationTypeEnum> get values => _$itemRemoveOperationTypeEnumValues;
  static ItemRemoveOperationTypeEnum valueOf(String name) => _$itemRemoveOperationTypeEnumValueOf(name);
}

