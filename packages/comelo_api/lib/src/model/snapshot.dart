//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/item.dart';
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/product_alias.dart';
import 'package:comelo_api/src/model/place.dart';
import 'package:comelo_api/src/model/product.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'snapshot.g.dart';

/// State of a household. `GET /households/{householdId}/snapshot` returns places that are not deleted and only items that are not closed. The sync fixtures (`api/fixtures/sync/`) use the same entity schemas in a wider state described by `fixture.schema.json`. 
///
/// Properties:
/// * [cursor] - Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received. 
/// * [places] 
/// * [products] 
/// * [items] 
/// * [productAliases] 
@BuiltValue()
abstract class Snapshot implements Built<Snapshot, SnapshotBuilder> {
  /// Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received. 
  @BuiltValueField(wireName: r'cursor')
  int get cursor;

  @BuiltValueField(wireName: r'places')
  BuiltList<Place> get places;

  @BuiltValueField(wireName: r'products')
  BuiltList<Product> get products;

  @BuiltValueField(wireName: r'items')
  BuiltList<Item> get items;

  @BuiltValueField(wireName: r'product_aliases')
  BuiltList<ProductAlias> get productAliases;

  Snapshot._();

  factory Snapshot([void updates(SnapshotBuilder b)]) = _$Snapshot;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SnapshotBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Snapshot> get serializer => _$SnapshotSerializer();
}

class _$SnapshotSerializer implements PrimitiveSerializer<Snapshot> {
  @override
  final Iterable<Type> types = const [Snapshot, _$Snapshot];

  @override
  final String wireName = r'Snapshot';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Snapshot object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'cursor';
    yield serializers.serialize(
      object.cursor,
      specifiedType: const FullType(int),
    );
    yield r'places';
    yield serializers.serialize(
      object.places,
      specifiedType: const FullType(BuiltList, [FullType(Place)]),
    );
    yield r'products';
    yield serializers.serialize(
      object.products,
      specifiedType: const FullType(BuiltList, [FullType(Product)]),
    );
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(Item)]),
    );
    yield r'product_aliases';
    yield serializers.serialize(
      object.productAliases,
      specifiedType: const FullType(BuiltList, [FullType(ProductAlias)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Snapshot object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SnapshotBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'cursor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.cursor = valueDes;
          break;
        case r'places':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Place)]),
          ) as BuiltList<Place>;
          result.places.replace(valueDes);
          break;
        case r'products':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Product)]),
          ) as BuiltList<Product>;
          result.products.replace(valueDes);
          break;
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Item)]),
          ) as BuiltList<Item>;
          result.items.replace(valueDes);
          break;
        case r'product_aliases':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(ProductAlias)]),
          ) as BuiltList<ProductAlias>;
          result.productAliases.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Snapshot deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SnapshotBuilder();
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


