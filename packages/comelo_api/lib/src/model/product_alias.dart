//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_alias.g.dart';

/// A product created offline (`old_product_id`) merged into the household product with the same barcode (`product_id`). Devices replace every local reference to the old id. `product_id` is always a real product: there are no chains. 
///
/// Properties:
/// * [oldProductId] 
/// * [productId] 
@BuiltValue()
abstract class ProductAlias implements Built<ProductAlias, ProductAliasBuilder> {
  @BuiltValueField(wireName: r'old_product_id')
  String get oldProductId;

  @BuiltValueField(wireName: r'product_id')
  String get productId;

  ProductAlias._();

  factory ProductAlias([void updates(ProductAliasBuilder b)]) = _$ProductAlias;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductAliasBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductAlias> get serializer => _$ProductAliasSerializer();
}

class _$ProductAliasSerializer implements PrimitiveSerializer<ProductAlias> {
  @override
  final Iterable<Type> types = const [ProductAlias, _$ProductAlias];

  @override
  final String wireName = r'ProductAlias';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductAlias object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'old_product_id';
    yield serializers.serialize(
      object.oldProductId,
      specifiedType: const FullType(String),
    );
    yield r'product_id';
    yield serializers.serialize(
      object.productId,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductAlias object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductAliasBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'old_product_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.oldProductId = valueDes;
          break;
        case r'product_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.productId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductAlias deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductAliasBuilder();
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


