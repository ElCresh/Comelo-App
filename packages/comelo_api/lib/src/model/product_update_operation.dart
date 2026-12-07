//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/product_update_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_update_operation.g.dart';

/// Changes the fields present of a product.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ProductUpdateOperation implements Built<ProductUpdateOperation, ProductUpdateOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ProductUpdateOperationTypeEnum get type;
  // enum typeEnum {  product.update,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ProductUpdateData get data;

  ProductUpdateOperation._();

  factory ProductUpdateOperation([void updates(ProductUpdateOperationBuilder b)]) = _$ProductUpdateOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductUpdateOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductUpdateOperation> get serializer => _$ProductUpdateOperationSerializer();
}

class _$ProductUpdateOperationSerializer implements PrimitiveSerializer<ProductUpdateOperation> {
  @override
  final Iterable<Type> types = const [ProductUpdateOperation, _$ProductUpdateOperation];

  @override
  final String wireName = r'ProductUpdateOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductUpdateOperation object, {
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
      specifiedType: const FullType(ProductUpdateOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(ProductUpdateData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductUpdateOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductUpdateOperationBuilder result,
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
            specifiedType: const FullType(ProductUpdateOperationTypeEnum),
          ) as ProductUpdateOperationTypeEnum;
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
            specifiedType: const FullType(ProductUpdateData),
          ) as ProductUpdateData;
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
  ProductUpdateOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductUpdateOperationBuilder();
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


class ProductUpdateOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'product.update')
  static const ProductUpdateOperationTypeEnum productPeriodUpdate = _$productUpdateOperationTypeEnum_productPeriodUpdate;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ProductUpdateOperationTypeEnum unknownDefaultOpenApi = _$productUpdateOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ProductUpdateOperationTypeEnum> get serializer => _$productUpdateOperationTypeEnumSerializer;

  const ProductUpdateOperationTypeEnum._(String name): super(name);

  static BuiltSet<ProductUpdateOperationTypeEnum> get values => _$productUpdateOperationTypeEnumValues;
  static ProductUpdateOperationTypeEnum valueOf(String name) => _$productUpdateOperationTypeEnumValueOf(name);
}

