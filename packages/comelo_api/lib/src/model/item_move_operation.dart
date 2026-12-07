//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/item_move_data.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_move_operation.g.dart';

/// Moves packages to another place.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ItemMoveOperation implements Built<ItemMoveOperation, ItemMoveOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ItemMoveOperationTypeEnum get type;
  // enum typeEnum {  item.move,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ItemMoveData get data;

  ItemMoveOperation._();

  factory ItemMoveOperation([void updates(ItemMoveOperationBuilder b)]) = _$ItemMoveOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemMoveOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemMoveOperation> get serializer => _$ItemMoveOperationSerializer();
}

class _$ItemMoveOperationSerializer implements PrimitiveSerializer<ItemMoveOperation> {
  @override
  final Iterable<Type> types = const [ItemMoveOperation, _$ItemMoveOperation];

  @override
  final String wireName = r'ItemMoveOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemMoveOperation object, {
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
      specifiedType: const FullType(ItemMoveOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(ItemMoveData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemMoveOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemMoveOperationBuilder result,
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
            specifiedType: const FullType(ItemMoveOperationTypeEnum),
          ) as ItemMoveOperationTypeEnum;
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
            specifiedType: const FullType(ItemMoveData),
          ) as ItemMoveData;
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
  ItemMoveOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemMoveOperationBuilder();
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


class ItemMoveOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'item.move')
  static const ItemMoveOperationTypeEnum itemPeriodMove = _$itemMoveOperationTypeEnum_itemPeriodMove;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ItemMoveOperationTypeEnum unknownDefaultOpenApi = _$itemMoveOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ItemMoveOperationTypeEnum> get serializer => _$itemMoveOperationTypeEnumSerializer;

  const ItemMoveOperationTypeEnum._(String name): super(name);

  static BuiltSet<ItemMoveOperationTypeEnum> get values => _$itemMoveOperationTypeEnumValues;
  static ItemMoveOperationTypeEnum valueOf(String name) => _$itemMoveOperationTypeEnumValueOf(name);
}

