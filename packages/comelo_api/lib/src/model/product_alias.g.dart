// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_alias.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductAlias extends ProductAlias {
  @override
  final String oldProductId;
  @override
  final String productId;

  factory _$ProductAlias([void Function(ProductAliasBuilder)? updates]) =>
      (ProductAliasBuilder()..update(updates))._build();

  _$ProductAlias._({required this.oldProductId, required this.productId})
      : super._();
  @override
  ProductAlias rebuild(void Function(ProductAliasBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductAliasBuilder toBuilder() => ProductAliasBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductAlias &&
        oldProductId == other.oldProductId &&
        productId == other.productId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oldProductId.hashCode);
    _$hash = $jc(_$hash, productId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductAlias')
          ..add('oldProductId', oldProductId)
          ..add('productId', productId))
        .toString();
  }
}

class ProductAliasBuilder
    implements Builder<ProductAlias, ProductAliasBuilder> {
  _$ProductAlias? _$v;

  String? _oldProductId;
  String? get oldProductId => _$this._oldProductId;
  set oldProductId(String? oldProductId) => _$this._oldProductId = oldProductId;

  String? _productId;
  String? get productId => _$this._productId;
  set productId(String? productId) => _$this._productId = productId;

  ProductAliasBuilder() {
    ProductAlias._defaults(this);
  }

  ProductAliasBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oldProductId = $v.oldProductId;
      _productId = $v.productId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductAlias other) {
    _$v = other as _$ProductAlias;
  }

  @override
  void update(void Function(ProductAliasBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductAlias build() => _build();

  _$ProductAlias _build() {
    final _$result = _$v ??
        _$ProductAlias._(
          oldProductId: BuiltValueNullFieldError.checkNotNull(
              oldProductId, r'ProductAlias', 'oldProductId'),
          productId: BuiltValueNullFieldError.checkNotNull(
              productId, r'ProductAlias', 'productId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
