//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/item_count_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_consume_operation.g.dart';

/// Packages eaten or used.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ItemConsumeOperation implements Built<ItemConsumeOperation, ItemConsumeOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ItemConsumeOperationTypeEnum get type;
  // enum typeEnum {  item.consume,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ItemCountData get data;

  ItemConsumeOperation._();

  factory ItemConsumeOperation([void updates(ItemConsumeOperationBuilder b)]) = _$ItemConsumeOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemConsumeOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemConsumeOperation> get serializer => _$ItemConsumeOperationSerializer();
}

class _$ItemConsumeOperationSerializer implements PrimitiveSerializer<ItemConsumeOperation> {
  @override
  final Iterable<Type> types = const [ItemConsumeOperation, _$ItemConsumeOperation];

  @override
  final String wireName = r'ItemConsumeOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemConsumeOperation object, {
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
      specifiedType: const FullType(ItemConsumeOperationTypeEnum),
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
    ItemConsumeOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemConsumeOperationBuilder result,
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
            specifiedType: const FullType(ItemConsumeOperationTypeEnum),
          ) as ItemConsumeOperationTypeEnum;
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
  ItemConsumeOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemConsumeOperationBuilder();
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


class ItemConsumeOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'item.consume')
  static const ItemConsumeOperationTypeEnum itemPeriodConsume = _$itemConsumeOperationTypeEnum_itemPeriodConsume;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ItemConsumeOperationTypeEnum unknownDefaultOpenApi = _$itemConsumeOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ItemConsumeOperationTypeEnum> get serializer => _$itemConsumeOperationTypeEnumSerializer;

  const ItemConsumeOperationTypeEnum._(String name): super(name);

  static BuiltSet<ItemConsumeOperationTypeEnum> get values => _$itemConsumeOperationTypeEnumValues;
  static ItemConsumeOperationTypeEnum valueOf(String name) => _$itemConsumeOperationTypeEnumValueOf(name);
}

