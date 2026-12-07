//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/product_proposal.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'product_search.g.dart';

/// Products of Open Food Facts that match a name search, at most 10.
///
/// Properties:
/// * [results] 
@BuiltValue()
abstract class ProductSearch implements Built<ProductSearch, ProductSearchBuilder> {
  @BuiltValueField(wireName: r'results')
  BuiltList<ProductProposal> get results;

  ProductSearch._();

  factory ProductSearch([void updates(ProductSearchBuilder b)]) = _$ProductSearch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ProductSearchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ProductSearch> get serializer => _$ProductSearchSerializer();
}

class _$ProductSearchSerializer implements PrimitiveSerializer<ProductSearch> {
  @override
  final Iterable<Type> types = const [ProductSearch, _$ProductSearch];

  @override
  final String wireName = r'ProductSearch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ProductSearch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'results';
    yield serializers.serialize(
      object.results,
      specifiedType: const FullType(BuiltList, [FullType(ProductProposal)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ProductSearch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ProductSearchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'results':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ProductProposal)]),
          ) as BuiltList<ProductProposal>;
          result.results.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ProductSearch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ProductSearchBuilder();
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


