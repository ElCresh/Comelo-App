// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Product extends Product {
  @override
  final String id;
  @override
  final String? barcode;
  @override
  final String? name;
  @override
  final String? brand;
  @override
  final String? packageDescription;
  @override
  final Shape? shape;
  @override
  final Shape resolvedShape;
  @override
  final int? typicalShelfLifeDays;
  @override
  final int? openedShelfLifeDays;
  @override
  final int? unitsPerPackage;

  factory _$Product([void Function(ProductBuilder)? updates]) =>
      (ProductBuilder()..update(updates))._build();

  _$Product._(
      {required this.id,
      this.barcode,
      this.name,
      this.brand,
      this.packageDescription,
      this.shape,
      required this.resolvedShape,
      this.typicalShelfLifeDays,
      this.openedShelfLifeDays,
      this.unitsPerPackage})
      : super._();
  @override
  Product rebuild(void Function(ProductBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductBuilder toBuilder() => ProductBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Product &&
        id == other.id &&
        barcode == other.barcode &&
        name == other.name &&
        brand == other.brand &&
        packageDescription == other.packageDescription &&
        shape == other.shape &&
        resolvedShape == other.resolvedShape &&
        typicalShelfLifeDays == other.typicalShelfLifeDays &&
        openedShelfLifeDays == other.openedShelfLifeDays &&
        unitsPerPackage == other.unitsPerPackage;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, barcode.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, brand.hashCode);
    _$hash = $jc(_$hash, packageDescription.hashCode);
    _$hash = $jc(_$hash, shape.hashCode);
    _$hash = $jc(_$hash, resolvedShape.hashCode);
    _$hash = $jc(_$hash, typicalShelfLifeDays.hashCode);
    _$hash = $jc(_$hash, openedShelfLifeDays.hashCode);
    _$hash = $jc(_$hash, unitsPerPackage.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Product')
          ..add('id', id)
          ..add('barcode', barcode)
          ..add('name', name)
          ..add('brand', brand)
          ..add('packageDescription', packageDescription)
          ..add('shape', shape)
          ..add('resolvedShape', resolvedShape)
          ..add('typicalShelfLifeDays', typicalShelfLifeDays)
          ..add('openedShelfLifeDays', openedShelfLifeDays)
          ..add('unitsPerPackage', unitsPerPackage))
        .toString();
  }
}

class ProductBuilder implements Builder<Product, ProductBuilder> {
  _$Product? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _barcode;
  String? get barcode => _$this._barcode;
  set barcode(String? barcode) => _$this._barcode = barcode;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _brand;
  String? get brand => _$this._brand;
  set brand(String? brand) => _$this._brand = brand;

  String? _packageDescription;
  String? get packageDescription => _$this._packageDescription;
  set packageDescription(String? packageDescription) =>
      _$this._packageDescription = packageDescription;

  Shape? _shape;
  Shape? get shape => _$this._shape;
  set shape(Shape? shape) => _$this._shape = shape;

  Shape? _resolvedShape;
  Shape? get resolvedShape => _$this._resolvedShape;
  set resolvedShape(Shape? resolvedShape) =>
      _$this._resolvedShape = resolvedShape;

  int? _typicalShelfLifeDays;
  int? get typicalShelfLifeDays => _$this._typicalShelfLifeDays;
  set typicalShelfLifeDays(int? typicalShelfLifeDays) =>
      _$this._typicalShelfLifeDays = typicalShelfLifeDays;

  int? _openedShelfLifeDays;
  int? get openedShelfLifeDays => _$this._openedShelfLifeDays;
  set openedShelfLifeDays(int? openedShelfLifeDays) =>
      _$this._openedShelfLifeDays = openedShelfLifeDays;

  int? _unitsPerPackage;
  int? get unitsPerPackage => _$this._unitsPerPackage;
  set unitsPerPackage(int? unitsPerPackage) =>
      _$this._unitsPerPackage = unitsPerPackage;

  ProductBuilder() {
    Product._defaults(this);
  }

  ProductBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _barcode = $v.barcode;
      _name = $v.name;
      _brand = $v.brand;
      _packageDescription = $v.packageDescription;
      _shape = $v.shape;
      _resolvedShape = $v.resolvedShape;
      _typicalShelfLifeDays = $v.typicalShelfLifeDays;
      _openedShelfLifeDays = $v.openedShelfLifeDays;
      _unitsPerPackage = $v.unitsPerPackage;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Product other) {
    _$v = other as _$Product;
  }

  @override
  void update(void Function(ProductBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Product build() => _build();

  _$Product _build() {
    final _$result = _$v ??
        _$Product._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'Product', 'id'),
          barcode: barcode,
          name: name,
          brand: brand,
          packageDescription: packageDescription,
          shape: shape,
          resolvedShape: BuiltValueNullFieldError.checkNotNull(
              resolvedShape, r'Product', 'resolvedShape'),
          typicalShelfLifeDays: typicalShelfLifeDays,
          openedShelfLifeDays: openedShelfLifeDays,
          unitsPerPackage: unitsPerPackage,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
