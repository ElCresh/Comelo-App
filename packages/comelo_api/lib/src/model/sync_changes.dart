//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:comelo_api/src/model/item.dart';
import 'package:built_collection/built_collection.dart';
import 'package:comelo_api/src/model/sync_changes_deleted.dart';
import 'package:comelo_api/src/model/product_alias.dart';
import 'package:comelo_api/src/model/place.dart';
import 'package:comelo_api/src/model/product.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'sync_changes.g.dart';

/// Current state of every row changed after the request's cursor, including the effects of the request itself. Items include closed ones (`closed: true`), so devices can drop them; deleted places are listed only by id. 
///
/// Properties:
/// * [places] 
/// * [products] 
/// * [items] 
/// * [productAliases] 
/// * [deleted] 
@BuiltValue()
abstract class SyncChanges implements Built<SyncChanges, SyncChangesBuilder> {
  @BuiltValueField(wireName: r'places')
  BuiltList<Place> get places;

  @BuiltValueField(wireName: r'products')
  BuiltList<Product> get products;

  @BuiltValueField(wireName: r'items')
  BuiltList<Item> get items;

  @BuiltValueField(wireName: r'product_aliases')
  BuiltList<ProductAlias> get productAliases;

  @BuiltValueField(wireName: r'deleted')
  SyncChangesDeleted get deleted;

  SyncChanges._();

  factory SyncChanges([void updates(SyncChangesBuilder b)]) = _$SyncChanges;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SyncChangesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SyncChanges> get serializer => _$SyncChangesSerializer();
}

class _$SyncChangesSerializer implements PrimitiveSerializer<SyncChanges> {
  @override
  final Iterable<Type> types = const [SyncChanges, _$SyncChanges];

  @override
  final String wireName = r'SyncChanges';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SyncChanges object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    yield r'deleted';
    yield serializers.serialize(
      object.deleted,
      specifiedType: const FullType(SyncChangesDeleted),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SyncChanges object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SyncChangesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        case r'deleted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SyncChangesDeleted),
          ) as SyncChangesDeleted;
          result.deleted.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SyncChanges deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SyncChangesBuilder();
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


