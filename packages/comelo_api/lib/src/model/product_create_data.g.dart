// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_create_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductCreateData extends ProductCreateData {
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

  factory _$ProductCreateData(
          [void Function(ProductCreateDataBuilder)? updates]) =>
      (ProductCreateDataBuilder()..update(updates))._build();

  _$ProductCreateData._(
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
  ProductCreateData rebuild(void Function(ProductCreateDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductCreateDataBuilder toBuilder() =>
      ProductCreateDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductCreateData &&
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
    return (newBuiltValueToStringHelper(r'ProductCreateData')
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

class ProductCreateDataBuilder
    implements Builder<ProductCreateData, ProductCreateDataBuilder> {
  _$ProductCreateData? _$v;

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

  ProductCreateDataBuilder() {
    ProductCreateData._defaults(this);
  }

  ProductCreateDataBuilder get _$this {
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
  void replace(ProductCreateData other) {
    _$v = other as _$ProductCreateData;
  }

  @override
  void update(void Function(ProductCreateDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductCreateData build() => _build();

  _$ProductCreateData _build() {
    final _$result = _$v ??
        _$ProductCreateData._(
          productId: BuiltValueNullFieldError.checkNotNull(
              productId, r'ProductCreateData', 'productId'),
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
