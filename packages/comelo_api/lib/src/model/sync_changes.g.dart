// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_changes.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SyncChanges extends SyncChanges {
  @override
  final BuiltList<Place> places;
  @override
  final BuiltList<Product> products;
  @override
  final BuiltList<Item> items;
  @override
  final BuiltList<ProductAlias> productAliases;
  @override
  final SyncChangesDeleted deleted;

  factory _$SyncChanges([void Function(SyncChangesBuilder)? updates]) =>
      (SyncChangesBuilder()..update(updates))._build();

  _$SyncChanges._(
      {required this.places,
      required this.products,
      required this.items,
      required this.productAliases,
      required this.deleted})
      : super._();
  @override
  SyncChanges rebuild(void Function(SyncChangesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SyncChangesBuilder toBuilder() => SyncChangesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncChanges &&
        places == other.places &&
        products == other.products &&
        items == other.items &&
        productAliases == other.productAliases &&
        deleted == other.deleted;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, places.hashCode);
    _$hash = $jc(_$hash, products.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, productAliases.hashCode);
    _$hash = $jc(_$hash, deleted.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SyncChanges')
          ..add('places', places)
          ..add('products', products)
          ..add('items', items)
          ..add('productAliases', productAliases)
          ..add('deleted', deleted))
        .toString();
  }
}

class SyncChangesBuilder implements Builder<SyncChanges, SyncChangesBuilder> {
  _$SyncChanges? _$v;

  ListBuilder<Place>? _places;
  ListBuilder<Place> get places => _$this._places ??= ListBuilder<Place>();
  set places(ListBuilder<Place>? places) => _$this._places = places;

  ListBuilder<Product>? _products;
  ListBuilder<Product> get products =>
      _$this._products ??= ListBuilder<Product>();
  set products(ListBuilder<Product>? products) => _$this._products = products;

  ListBuilder<Item>? _items;
  ListBuilder<Item> get items => _$this._items ??= ListBuilder<Item>();
  set items(ListBuilder<Item>? items) => _$this._items = items;

  ListBuilder<ProductAlias>? _productAliases;
  ListBuilder<ProductAlias> get productAliases =>
      _$this._productAliases ??= ListBuilder<ProductAlias>();
  set productAliases(ListBuilder<ProductAlias>? productAliases) =>
      _$this._productAliases = productAliases;

  SyncChangesDeletedBuilder? _deleted;
  SyncChangesDeletedBuilder get deleted =>
      _$this._deleted ??= SyncChangesDeletedBuilder();
  set deleted(SyncChangesDeletedBuilder? deleted) => _$this._deleted = deleted;

  SyncChangesBuilder() {
    SyncChanges._defaults(this);
  }

  SyncChangesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _places = $v.places.toBuilder();
      _products = $v.products.toBuilder();
      _items = $v.items.toBuilder();
      _productAliases = $v.productAliases.toBuilder();
      _deleted = $v.deleted.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncChanges other) {
    _$v = other as _$SyncChanges;
  }

  @override
  void update(void Function(SyncChangesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SyncChanges build() => _build();

  _$SyncChanges _build() {
    _$SyncChanges _$result;
    try {
      _$result = _$v ??
          _$SyncChanges._(
            places: places.build(),
            products: products.build(),
            items: items.build(),
            productAliases: productAliases.build(),
            deleted: deleted.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'places';
        places.build();
        _$failedField = 'products';
        products.build();
        _$failedField = 'items';
        items.build();
        _$failedField = 'productAliases';
        productAliases.build();
        _$failedField = 'deleted';
        deleted.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SyncChanges', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
