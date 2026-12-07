//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/item_open_data.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'item_open_operation.g.dart';

/// Opens one package into a new opened item.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ItemOpenOperation implements Built<ItemOpenOperation, ItemOpenOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ItemOpenOperationTypeEnum get type;
  // enum typeEnum {  item.open,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ItemOpenData get data;

  ItemOpenOperation._();

  factory ItemOpenOperation([void updates(ItemOpenOperationBuilder b)]) = _$ItemOpenOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItemOpenOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ItemOpenOperation> get serializer => _$ItemOpenOperationSerializer();
}

class _$ItemOpenOperationSerializer implements PrimitiveSerializer<ItemOpenOperation> {
  @override
  final Iterable<Type> types = const [ItemOpenOperation, _$ItemOpenOperation];

  @override
  final String wireName = r'ItemOpenOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ItemOpenOperation object, {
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
      specifiedType: const FullType(ItemOpenOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(ItemOpenData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ItemOpenOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItemOpenOperationBuilder result,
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
            specifiedType: const FullType(ItemOpenOperationTypeEnum),
          ) as ItemOpenOperationTypeEnum;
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
            specifiedType: const FullType(ItemOpenData),
          ) as ItemOpenData;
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
  ItemOpenOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItemOpenOperationBuilder();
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


class ItemOpenOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'item.open')
  static const ItemOpenOperationTypeEnum itemPeriodOpen = _$itemOpenOperationTypeEnum_itemPeriodOpen;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ItemOpenOperationTypeEnum unknownDefaultOpenApi = _$itemOpenOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ItemOpenOperationTypeEnum> get serializer => _$itemOpenOperationTypeEnumSerializer;

  const ItemOpenOperationTypeEnum._(String name): super(name);

  static BuiltSet<ItemOpenOperationTypeEnum> get values => _$itemOpenOperationTypeEnumValues;
  static ItemOpenOperationTypeEnum valueOf(String name) => _$itemOpenOperationTypeEnumValueOf(name);
}

