// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_add_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemAddData extends ItemAddData {
  @override
  final String itemId;
  @override
  final String productId;
  @override
  final String placeId;
  @override
  final int count;
  @override
  final Date? expiryDate;
  @override
  final bool? expiryMonthOnly;
  @override
  final bool? countsPieces;

  factory _$ItemAddData([void Function(ItemAddDataBuilder)? updates]) =>
      (ItemAddDataBuilder()..update(updates))._build();

  _$ItemAddData._(
      {required this.itemId,
      required this.productId,
      required this.placeId,
      required this.count,
      this.expiryDate,
      this.expiryMonthOnly,
      this.countsPieces})
      : super._();
  @override
  ItemAddData rebuild(void Function(ItemAddDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemAddDataBuilder toBuilder() => ItemAddDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemAddData &&
        itemId == other.itemId &&
        productId == other.productId &&
        placeId == other.placeId &&
        count == other.count &&
        expiryDate == other.expiryDate &&
        expiryMonthOnly == other.expiryMonthOnly &&
        countsPieces == other.countsPieces;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemId.hashCode);
    _$hash = $jc(_$hash, productId.hashCode);
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jc(_$hash, count.hashCode);
    _$hash = $jc(_$hash, expiryDate.hashCode);
    _$hash = $jc(_$hash, expiryMonthOnly.hashCode);
    _$hash = $jc(_$hash, countsPieces.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemAddData')
          ..add('itemId', itemId)
          ..add('productId', productId)
          ..add('placeId', placeId)
          ..add('count', count)
          ..add('expiryDate', expiryDate)
          ..add('expiryMonthOnly', expiryMonthOnly)
          ..add('countsPieces', countsPieces))
        .toString();
  }
}

class ItemAddDataBuilder implements Builder<ItemAddData, ItemAddDataBuilder> {
  _$ItemAddData? _$v;

  String? _itemId;
  String? get itemId => _$this._itemId;
  set itemId(String? itemId) => _$this._itemId = itemId;

  String? _productId;
  String? get productId => _$this._productId;
  set productId(String? productId) => _$this._productId = productId;

  String? _placeId;
  String? get placeId => _$this._placeId;
  set placeId(String? placeId) => _$this._placeId = placeId;

  int? _count;
  int? get count => _$this._count;
  set count(int? count) => _$this._count = count;

  Date? _expiryDate;
  Date? get expiryDate => _$this._expiryDate;
  set expiryDate(Date? expiryDate) => _$this._expiryDate = expiryDate;

  bool? _expiryMonthOnly;
  bool? get expiryMonthOnly => _$this._expiryMonthOnly;
  set expiryMonthOnly(bool? expiryMonthOnly) =>
      _$this._expiryMonthOnly = expiryMonthOnly;

  bool? _countsPieces;
  bool? get countsPieces => _$this._countsPieces;
  set countsPieces(bool? countsPieces) => _$this._countsPieces = countsPieces;

  ItemAddDataBuilder() {
    ItemAddData._defaults(this);
  }

  ItemAddDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemId = $v.itemId;
      _productId = $v.productId;
      _placeId = $v.placeId;
      _count = $v.count;
      _expiryDate = $v.expiryDate;
      _expiryMonthOnly = $v.expiryMonthOnly;
      _countsPieces = $v.countsPieces;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemAddData other) {
    _$v = other as _$ItemAddData;
  }

  @override
  void update(void Function(ItemAddDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemAddData build() => _build();

  _$ItemAddData _build() {
    final _$result = _$v ??
        _$ItemAddData._(
          itemId: BuiltValueNullFieldError.checkNotNull(
              itemId, r'ItemAddData', 'itemId'),
          productId: BuiltValueNullFieldError.checkNotNull(
              productId, r'ItemAddData', 'productId'),
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'ItemAddData', 'placeId'),
          count: BuiltValueNullFieldError.checkNotNull(
              count, r'ItemAddData', 'count'),
          expiryDate: expiryDate,
          expiryMonthOnly: expiryMonthOnly,
          countsPieces: countsPieces,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
