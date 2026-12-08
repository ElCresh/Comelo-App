// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Item extends Item {
  @override
  final String id;
  @override
  final String productId;
  @override
  final String placeId;
  @override
  final int count;
  @override
  final Date? expiryDate;
  @override
  final bool expiryMonthOnly;
  @override
  final Date? openedOn;
  @override
  final int? openedShelfLifeDays;
  @override
  final bool closed;
  @override
  final bool countsPieces;
  @override
  final DateTime createdAt;

  factory _$Item([void Function(ItemBuilder)? updates]) =>
      (ItemBuilder()..update(updates))._build();

  _$Item._(
      {required this.id,
      required this.productId,
      required this.placeId,
      required this.count,
      this.expiryDate,
      required this.expiryMonthOnly,
      this.openedOn,
      this.openedShelfLifeDays,
      required this.closed,
      required this.countsPieces,
      required this.createdAt})
      : super._();
  @override
  Item rebuild(void Function(ItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemBuilder toBuilder() => ItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Item &&
        id == other.id &&
        productId == other.productId &&
        placeId == other.placeId &&
        count == other.count &&
        expiryDate == other.expiryDate &&
        expiryMonthOnly == other.expiryMonthOnly &&
        openedOn == other.openedOn &&
        openedShelfLifeDays == other.openedShelfLifeDays &&
        closed == other.closed &&
        countsPieces == other.countsPieces &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, productId.hashCode);
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jc(_$hash, count.hashCode);
    _$hash = $jc(_$hash, expiryDate.hashCode);
    _$hash = $jc(_$hash, expiryMonthOnly.hashCode);
    _$hash = $jc(_$hash, openedOn.hashCode);
    _$hash = $jc(_$hash, openedShelfLifeDays.hashCode);
    _$hash = $jc(_$hash, closed.hashCode);
    _$hash = $jc(_$hash, countsPieces.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Item')
          ..add('id', id)
          ..add('productId', productId)
          ..add('placeId', placeId)
          ..add('count', count)
          ..add('expiryDate', expiryDate)
          ..add('expiryMonthOnly', expiryMonthOnly)
          ..add('openedOn', openedOn)
          ..add('openedShelfLifeDays', openedShelfLifeDays)
          ..add('closed', closed)
          ..add('countsPieces', countsPieces)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class ItemBuilder implements Builder<Item, ItemBuilder> {
  _$Item? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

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

  Date? _openedOn;
  Date? get openedOn => _$this._openedOn;
  set openedOn(Date? openedOn) => _$this._openedOn = openedOn;

  int? _openedShelfLifeDays;
  int? get openedShelfLifeDays => _$this._openedShelfLifeDays;
  set openedShelfLifeDays(int? openedShelfLifeDays) =>
      _$this._openedShelfLifeDays = openedShelfLifeDays;

  bool? _closed;
  bool? get closed => _$this._closed;
  set closed(bool? closed) => _$this._closed = closed;

  bool? _countsPieces;
  bool? get countsPieces => _$this._countsPieces;
  set countsPieces(bool? countsPieces) => _$this._countsPieces = countsPieces;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  ItemBuilder() {
    Item._defaults(this);
  }

  ItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _productId = $v.productId;
      _placeId = $v.placeId;
      _count = $v.count;
      _expiryDate = $v.expiryDate;
      _expiryMonthOnly = $v.expiryMonthOnly;
      _openedOn = $v.openedOn;
      _openedShelfLifeDays = $v.openedShelfLifeDays;
      _closed = $v.closed;
      _countsPieces = $v.countsPieces;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Item other) {
    _$v = other as _$Item;
  }

  @override
  void update(void Function(ItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Item build() => _build();

  _$Item _build() {
    final _$result = _$v ??
        _$Item._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'Item', 'id'),
          productId: BuiltValueNullFieldError.checkNotNull(
              productId, r'Item', 'productId'),
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'Item', 'placeId'),
          count: BuiltValueNullFieldError.checkNotNull(count, r'Item', 'count'),
          expiryDate: expiryDate,
          expiryMonthOnly: BuiltValueNullFieldError.checkNotNull(
              expiryMonthOnly, r'Item', 'expiryMonthOnly'),
          openedOn: openedOn,
          openedShelfLifeDays: openedShelfLifeDays,
          closed:
              BuiltValueNullFieldError.checkNotNull(closed, r'Item', 'closed'),
          countsPieces: BuiltValueNullFieldError.checkNotNull(
              countsPieces, r'Item', 'countsPieces'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'Item', 'createdAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
