//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/shape.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_update_data.g.dart';

/// Writes the fields present (null clears a field). `unknown_product` if the product does not exist after aliases; `invalid_barcode` for a barcode that is not valid or is an in-store or restricted-circulation code, `barcode_in_use` for one that belongs to another product of the household; `invalid_data` if `barcode` and `name` would both be null. A rejection applies no field. 
///
/// Properties:
/// * [productId] 
/// * [barcode] - As scanned; normalized by the server.
/// * [name] 
/// * [brand] 
/// * [packageDescription] 
/// * [shape] 
/// * [typicalShelfLifeDays] 
/// * [openedShelfLifeDays] 
/// * [unitsPerPackage] - Pieces per package; optional, so older clients that omit it leave it unchanged.
@BuiltValue()
abstract class ProductUpdateData implements Built<ProductUpdateData, ProductUpdateDataBuilder> {
  @BuiltValueField(wireName: r'product_id')
  String get productId;

  /// As scanned; normalized by the server.
  @BuiltValueField(wireName: r'barcode')
  String? get barcode;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'brand')
  String? get brand;

  @BuiltValueField(wireName: r'package_description')
  String? get packageDescription;

  @BuiltValueField(wireName: r'shape')
  Shape? get shape;
  // enum shapeEnum {  jar,  bottle,  can,  box,  carton,  bag,  tray,  egg-carton,  generic,  };

  @BuiltValueField(wireName: r'typical_shelf_life_days')
  int? get typicalShelfLifeDays;

  @BuiltValueField(wireName: r'opened_shelf_life_days')
  int? get openedShelfLifeDays;

  /// Pieces per package; optional, so older clients that omit it leave it unchanged.
  @BuiltValueField(wireName: r'units_per_package')
  int? get unitsPerPackage;

  ProductUpdateData._();

  factory ProductUpdateData([void updates(ProductUpdateDataBuilder b)]) = _$ProductUpdateData;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductUpdateDataBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductUpdateData> get serializer => _$ProductUpdateDataSerializer();
}

class _$ProductUpdateDataSerializer implements PrimitiveSerializer<ProductUpdateData> {
  @override
  final Iterable<Type> types = const [ProductUpdateData, _$ProductUpdateData];

  @override
  final String wireName = r'ProductUpdateData';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductUpdateData object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'product_id';
    yield serializers.serialize(
      object.productId,
      specifiedType: const FullType(String),
    );
    if (object.barcode != null) {
      yield r'barcode';
      yield serializers.serialize(
        object.barcode,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.brand != null) {
      yield r'brand';
      yield serializers.serialize(
        object.brand,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.packageDescription != null) {
      yield r'package_description';
      yield serializers.serialize(
        object.packageDescription,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.shape != null) {
      yield r'shape';
      yield serializers.serialize(
        object.shape,
        specifiedType: const FullType.nullable(Shape),
      );
    }
    if (object.typicalShelfLifeDays != null) {
      yield r'typical_shelf_life_days';
      yield serializers.serialize(
        object.typicalShelfLifeDays,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.openedShelfLifeDays != null) {
      yield r'opened_shelf_life_days';
      yield serializers.serialize(
        object.openedShelfLifeDays,
        specifiedType: const FullType.nullable(int),
      );
    }
    if (object.unitsPerPackage != null) {
      yield r'units_per_package';
      yield serializers.serialize(
        object.unitsPerPackage,
        specifiedType: const FullType.nullable(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductUpdateData object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductUpdateDataBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'product_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.productId = valueDes;
          break;
        case r'barcode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.barcode = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'brand':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.brand = valueDes;
          break;
        case r'package_description':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.packageDescription = valueDes;
          break;
        case r'shape':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Shape),
          ) as Shape?;
          if (valueDes == null) continue;
          result.shape = valueDes;
          break;
        case r'typical_shelf_life_days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.typicalShelfLifeDays = valueDes;
          break;
        case r'opened_shelf_life_days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.openedShelfLifeDays = valueDes;
          break;
        case r'units_per_package':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.unitsPerPackage = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductUpdateData deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductUpdateDataBuilder();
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


