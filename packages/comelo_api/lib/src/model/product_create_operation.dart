//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/product_create_data.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_create_operation.g.dart';

/// Adds a product to the catalog, or merges it into the product with the same barcode.
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [data] 
@BuiltValue()
abstract class ProductCreateOperation implements Built<ProductCreateOperation, ProductCreateOperationBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  ProductCreateOperationTypeEnum get type;
  // enum typeEnum {  product.create,  };

  @BuiltValueField(wireName: r'occurred_at')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'data')
  ProductCreateData get data;

  ProductCreateOperation._();

  factory ProductCreateOperation([void updates(ProductCreateOperationBuilder b)]) = _$ProductCreateOperation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductCreateOperationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductCreateOperation> get serializer => _$ProductCreateOperationSerializer();
}

class _$ProductCreateOperationSerializer implements PrimitiveSerializer<ProductCreateOperation> {
  @override
  final Iterable<Type> types = const [ProductCreateOperation, _$ProductCreateOperation];

  @override
  final String wireName = r'ProductCreateOperation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductCreateOperation object, {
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
      specifiedType: const FullType(ProductCreateOperationTypeEnum),
    );
    yield r'occurred_at';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'data';
    yield serializers.serialize(
      object.data,
      specifiedType: const FullType(ProductCreateData),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductCreateOperation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductCreateOperationBuilder result,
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
            specifiedType: const FullType(ProductCreateOperationTypeEnum),
          ) as ProductCreateOperationTypeEnum;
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
            specifiedType: const FullType(ProductCreateData),
          ) as ProductCreateData;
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
  ProductCreateOperation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductCreateOperationBuilder();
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


class ProductCreateOperationTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'product.create')
  static const ProductCreateOperationTypeEnum productPeriodCreate = _$productCreateOperationTypeEnum_productPeriodCreate;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const ProductCreateOperationTypeEnum unknownDefaultOpenApi = _$productCreateOperationTypeEnum_unknownDefaultOpenApi;

  static Serializer<ProductCreateOperationTypeEnum> get serializer => _$productCreateOperationTypeEnumSerializer;

  const ProductCreateOperationTypeEnum._(String name): super(name);

  static BuiltSet<ProductCreateOperationTypeEnum> get values => _$productCreateOperationTypeEnumValues;
  static ProductCreateOperationTypeEnum valueOf(String name) => _$productCreateOperationTypeEnumValueOf(name);
}

