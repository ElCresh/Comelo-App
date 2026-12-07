//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/shape.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'barcode_lookup.g.dart';

/// Product data from Open Food Facts for a barcode (data under the ODbL; credit Open Food Facts). All fields except `barcode` and `found` are null (or empty) when the product is not found. The server truncates the Open Food Facts texts to the lengths of the product fields they fill (`name` 150, `brand` 100, `package_description` 50). 
///
/// Properties:
/// * [barcode] - The code normalized to EAN-13.
/// * [found] 
/// * [name] - Open Food Facts `product_name`, truncated to 150 characters.
/// * [brand] - Open Food Facts `brands`, truncated to 100 characters.
/// * [quantity] - Open Food Facts `quantity`, proposed as `package_description`; truncated to 50 characters.
/// * [shape] - Shape derived from Open Food Facts: the first `packagings[].shape` in the `packaging_shapes` map of `data/packaging-shapes.json`, otherwise the first of `categories_tags`, from the most specific, in its `categories` map; null if neither matches (clients then show `generic`). 
/// * [categories] - Open Food Facts `categories_tags`, from the most general to the most specific.
@BuiltValue()
abstract class BarcodeLookup implements Built<BarcodeLookup, BarcodeLookupBuilder> {
  /// The code normalized to EAN-13.
  @BuiltValueField(wireName: r'barcode')
  String get barcode;

  @BuiltValueField(wireName: r'found')
  bool get found;

  /// Open Food Facts `product_name`, truncated to 150 characters.
  @BuiltValueField(wireName: r'name')
  String? get name;

  /// Open Food Facts `brands`, truncated to 100 characters.
  @BuiltValueField(wireName: r'brand')
  String? get brand;

  /// Open Food Facts `quantity`, proposed as `package_description`; truncated to 50 characters.
  @BuiltValueField(wireName: r'quantity')
  String? get quantity;

  /// Shape derived from Open Food Facts: the first `packagings[].shape` in the `packaging_shapes` map of `data/packaging-shapes.json`, otherwise the first of `categories_tags`, from the most specific, in its `categories` map; null if neither matches (clients then show `generic`). 
  @BuiltValueField(wireName: r'shape')
  Shape? get shape;
  // enum shapeEnum {  jar,  bottle,  can,  box,  carton,  bag,  tray,  egg-carton,  generic,  };

  /// Open Food Facts `categories_tags`, from the most general to the most specific.
  @BuiltValueField(wireName: r'categories')
  BuiltList<String> get categories;

  BarcodeLookup._();

  factory BarcodeLookup([void updates(BarcodeLookupBuilder b)]) = _$BarcodeLookup;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BarcodeLookupBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BarcodeLookup> get serializer => _$BarcodeLookupSerializer();
}

class _$BarcodeLookupSerializer implements PrimitiveSerializer<BarcodeLookup> {
  @override
  final Iterable<Type> types = const [BarcodeLookup, _$BarcodeLookup];

  @override
  final String wireName = r'BarcodeLookup';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BarcodeLookup object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'barcode';
    yield serializers.serialize(
      object.barcode,
      specifiedType: const FullType(String),
    );
    yield r'found';
    yield serializers.serialize(
      object.found,
      specifiedType: const FullType(bool),
    );
    yield r'name';
    yield object.name == null ? null : serializers.serialize(
      object.name,
      specifiedType: const FullType.nullable(String),
    );
    yield r'brand';
    yield object.brand == null ? null : serializers.serialize(
      object.brand,
      specifiedType: const FullType.nullable(String),
    );
    yield r'quantity';
    yield object.quantity == null ? null : serializers.serialize(
      object.quantity,
      specifiedType: const FullType.nullable(String),
    );
    yield r'shape';
    yield object.shape == null ? null : serializers.serialize(
      object.shape,
      specifiedType: const FullType.nullable(Shape),
    );
    yield r'categories';
    yield serializers.serialize(
      object.categories,
      specifiedType: const FullType(BuiltList, [FullType(String)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BarcodeLookup object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BarcodeLookupBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'barcode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.barcode = valueDes;
          break;
        case r'found':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.found = valueDes;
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
        case r'quantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.quantity = valueDes;
          break;
        case r'shape':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Shape),
          ) as Shape?;
          if (valueDes == null) continue;
          result.shape = valueDes;
          break;
        case r'categories':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(String)]),
          ) as BuiltList<String>;
          result.categories.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BarcodeLookup deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BarcodeLookupBuilder();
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


