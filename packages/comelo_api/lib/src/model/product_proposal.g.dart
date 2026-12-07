// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_proposal.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductProposal extends ProductProposal {
  @override
  final String barcode;
  @override
  final String name;
  @override
  final String? brand;
  @override
  final String? quantity;
  @override
  final Shape? shape;

  factory _$ProductProposal([void Function(ProductProposalBuilder)? updates]) =>
      (ProductProposalBuilder()..update(updates))._build();

  _$ProductProposal._(
      {required this.barcode,
      required this.name,
      this.brand,
      this.quantity,
      this.shape})
      : super._();
  @override
  ProductProposal rebuild(void Function(ProductProposalBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductProposalBuilder toBuilder() => ProductProposalBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductProposal &&
        barcode == other.barcode &&
        name == other.name &&
        brand == other.brand &&
        quantity == other.quantity &&
        shape == other.shape;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, barcode.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, brand.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, shape.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductProposal')
          ..add('barcode', barcode)
          ..add('name', name)
          ..add('brand', brand)
          ..add('quantity', quantity)
          ..add('shape', shape))
        .toString();
  }
}

class ProductProposalBuilder
    implements Builder<ProductProposal, ProductProposalBuilder> {
  _$ProductProposal? _$v;

  String? _barcode;
  String? get barcode => _$this._barcode;
  set barcode(String? barcode) => _$this._barcode = barcode;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _brand;
  String? get brand => _$this._brand;
  set brand(String? brand) => _$this._brand = brand;

  String? _quantity;
  String? get quantity => _$this._quantity;
  set quantity(String? quantity) => _$this._quantity = quantity;

  Shape? _shape;
  Shape? get shape => _$this._shape;
  set shape(Shape? shape) => _$this._shape = shape;

  ProductProposalBuilder() {
    ProductProposal._defaults(this);
  }

  ProductProposalBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _barcode = $v.barcode;
      _name = $v.name;
      _brand = $v.brand;
      _quantity = $v.quantity;
      _shape = $v.shape;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductProposal other) {
    _$v = other as _$ProductProposal;
  }

  @override
  void update(void Function(ProductProposalBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductProposal build() => _build();

  _$ProductProposal _build() {
    final _$result = _$v ??
        _$ProductProposal._(
          barcode: BuiltValueNullFieldError.checkNotNull(
              barcode, r'ProductProposal', 'barcode'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'ProductProposal', 'name'),
          brand: brand,
          quantity: quantity,
          shape: shape,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
