//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/shape.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_proposal.g.dart';

/// One product of Open Food Facts proposed by a name search (data under the ODbL; credit Open Food Facts). Texts are truncated to the lengths of the product fields they fill. 
///
/// Properties:
/// * [barcode] - Product barcode normalized to EAN-13; never an in-store code.
/// * [name] - Name in the language of the account, otherwise Open Food Facts `product_name`.
/// * [brand] - Open Food Facts brands, comma separated.
/// * [quantity] - Open Food Facts `quantity`, proposed as `package_description`.
/// * [shape] - Shape derived from Open Food Facts as for `BarcodeLookup.shape`; null if nothing matches (clients then show `generic`). 
@BuiltValue()
abstract class ProductProposal implements Built<ProductProposal, ProductProposalBuilder> {
  /// Product barcode normalized to EAN-13; never an in-store code.
  @BuiltValueField(wireName: r'barcode')
  String get barcode;

  /// Name in the language of the account, otherwise Open Food Facts `product_name`.
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Open Food Facts brands, comma separated.
  @BuiltValueField(wireName: r'brand')
  String? get brand;

  /// Open Food Facts `quantity`, proposed as `package_description`.
  @BuiltValueField(wireName: r'quantity')
  String? get quantity;

  /// Shape derived from Open Food Facts as for `BarcodeLookup.shape`; null if nothing matches (clients then show `generic`). 
  @BuiltValueField(wireName: r'shape')
  Shape? get shape;
  // enum shapeEnum {  jar,  bottle,  can,  box,  carton,  bag,  tray,  egg-carton,  generic,  };

  ProductProposal._();

  factory ProductProposal([void updates(ProductProposalBuilder b)]) = _$ProductProposal;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductProposalBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductProposal> get serializer => _$ProductProposalSerializer();
}

class _$ProductProposalSerializer implements PrimitiveSerializer<ProductProposal> {
  @override
  final Iterable<Type> types = const [ProductProposal, _$ProductProposal];

  @override
  final String wireName = r'ProductProposal';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductProposal object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'barcode';
    yield serializers.serialize(
      object.barcode,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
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
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductProposal object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductProposalBuilder result,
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
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductProposal deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductProposalBuilder();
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


