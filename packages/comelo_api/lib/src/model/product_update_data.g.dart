// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_update_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductUpdateData extends ProductUpdateData {
  @override
  final String productId;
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
  final int? typicalShelfLifeDays;
  @override
  final int? openedShelfLifeDays;
  @override
  final int? unitsPerPackage;

  factory _$ProductUpdateData(
          [void Function(ProductUpdateDataBuilder)? updates]) =>
      (ProductUpdateDataBuilder()..update(updates))._build();

  _$ProductUpdateData._(
      {required this.productId,
      this.barcode,
      this.name,
      this.brand,
      this.packageDescription,
      this.shape,
      this.typicalShelfLifeDays,
      this.openedShelfLifeDays,
      this.unitsPerPackage})
      : super._();
  @override
  ProductUpdateData rebuild(void Function(ProductUpdateDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductUpdateDataBuilder toBuilder() =>
      ProductUpdateDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductUpdateData &&
        productId == other.productId &&
        barcode == other.barcode &&
        name == other.name &&
        brand == other.brand &&
        packageDescription == other.packageDescription &&
        shape == other.shape &&
        typicalShelfLifeDays == other.typicalShelfLifeDays &&
        openedShelfLifeDays == other.openedShelfLifeDays &&
        unitsPerPackage == other.unitsPerPackage;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, productId.hashCode);
    _$hash = $jc(_$hash, barcode.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, brand.hashCode);
    _$hash = $jc(_$hash, packageDescription.hashCode);
    _$hash = $jc(_$hash, shape.hashCode);
    _$hash = $jc(_$hash, typicalShelfLifeDays.hashCode);
    _$hash = $jc(_$hash, openedShelfLifeDays.hashCode);
    _$hash = $jc(_$hash, unitsPerPackage.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductUpdateData')
          ..add('productId', productId)
          ..add('barcode', barcode)
          ..add('name', name)
          ..add('brand', brand)
          ..add('packageDescription', packageDescription)
          ..add('shape', shape)
          ..add('typicalShelfLifeDays', typicalShelfLifeDays)
          ..add('openedShelfLifeDays', openedShelfLifeDays)
          ..add('unitsPerPackage', unitsPerPackage))
        .toString();
  }
}

class ProductUpdateDataBuilder
    implements Builder<ProductUpdateData, ProductUpdateDataBuilder> {
  _$ProductUpdateData? _$v;

  String? _productId;
  String? get productId => _$this._productId;
  set productId(String? productId) => _$this._productId = productId;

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

  ProductUpdateDataBuilder() {
    ProductUpdateData._defaults(this);
  }

  ProductUpdateDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _productId = $v.productId;
      _barcode = $v.barcode;
      _name = $v.name;
      _brand = $v.brand;
      _packageDescription = $v.packageDescription;
      _shape = $v.shape;
      _typicalShelfLifeDays = $v.typicalShelfLifeDays;
      _openedShelfLifeDays = $v.openedShelfLifeDays;
      _unitsPerPackage = $v.unitsPerPackage;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductUpdateData other) {
    _$v = other as _$ProductUpdateData;
  }

  @override
  void update(void Function(ProductUpdateDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductUpdateData build() => _build();

  _$ProductUpdateData _build() {
    final _$result = _$v ??
        _$ProductUpdateData._(
          productId: BuiltValueNullFieldError.checkNotNull(
              productId, r'ProductUpdateData', 'productId'),
          barcode: barcode,
          name: name,
          brand: brand,
          packageDescription: packageDescription,
          shape: shape,
          typicalShelfLifeDays: typicalShelfLifeDays,
          openedShelfLifeDays: openedShelfLifeDays,
          unitsPerPackage: unitsPerPackage,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
