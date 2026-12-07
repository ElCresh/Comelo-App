// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'snapshot.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Snapshot extends Snapshot {
  @override
  final int cursor;
  @override
  final BuiltList<Place> places;
  @override
  final BuiltList<Product> products;
  @override
  final BuiltList<Item> items;
  @override
  final BuiltList<ProductAlias> productAliases;

  factory _$Snapshot([void Function(SnapshotBuilder)? updates]) =>
      (SnapshotBuilder()..update(updates))._build();

  _$Snapshot._(
      {required this.cursor,
      required this.places,
      required this.products,
      required this.items,
      required this.productAliases})
      : super._();
  @override
  Snapshot rebuild(void Function(SnapshotBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SnapshotBuilder toBuilder() => SnapshotBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Snapshot &&
        cursor == other.cursor &&
        places == other.places &&
        products == other.products &&
        items == other.items &&
        productAliases == other.productAliases;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cursor.hashCode);
    _$hash = $jc(_$hash, places.hashCode);
    _$hash = $jc(_$hash, products.hashCode);
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, productAliases.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Snapshot')
          ..add('cursor', cursor)
          ..add('places', places)
          ..add('products', products)
          ..add('items', items)
          ..add('productAliases', productAliases))
        .toString();
  }
}

class SnapshotBuilder implements Builder<Snapshot, SnapshotBuilder> {
  _$Snapshot? _$v;

  int? _cursor;
  int? get cursor => _$this._cursor;
  set cursor(int? cursor) => _$this._cursor = cursor;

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

  SnapshotBuilder() {
    Snapshot._defaults(this);
  }

  SnapshotBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cursor = $v.cursor;
      _places = $v.places.toBuilder();
      _products = $v.products.toBuilder();
      _items = $v.items.toBuilder();
      _productAliases = $v.productAliases.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Snapshot other) {
    _$v = other as _$Snapshot;
  }

  @override
  void update(void Function(SnapshotBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Snapshot build() => _build();

  _$Snapshot _build() {
    _$Snapshot _$result;
    try {
      _$result = _$v ??
          _$Snapshot._(
            cursor: BuiltValueNullFieldError.checkNotNull(
                cursor, r'Snapshot', 'cursor'),
            places: places.build(),
            products: products.build(),
            items: items.build(),
            productAliases: productAliases.build(),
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
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Snapshot', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
