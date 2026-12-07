// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_update_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemUpdateData extends ItemUpdateData {
  @override
  final String itemId;
  @override
  final Date? expiryDate;
  @override
  final bool? expiryMonthOnly;
  @override
  final Date? openedOn;
  @override
  final int? openedShelfLifeDays;

  factory _$ItemUpdateData([void Function(ItemUpdateDataBuilder)? updates]) =>
      (ItemUpdateDataBuilder()..update(updates))._build();

  _$ItemUpdateData._(
      {required this.itemId,
      this.expiryDate,
      this.expiryMonthOnly,
      this.openedOn,
      this.openedShelfLifeDays})
      : super._();
  @override
  ItemUpdateData rebuild(void Function(ItemUpdateDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemUpdateDataBuilder toBuilder() => ItemUpdateDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemUpdateData &&
        itemId == other.itemId &&
        expiryDate == other.expiryDate &&
        expiryMonthOnly == other.expiryMonthOnly &&
        openedOn == other.openedOn &&
        openedShelfLifeDays == other.openedShelfLifeDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemId.hashCode);
    _$hash = $jc(_$hash, expiryDate.hashCode);
    _$hash = $jc(_$hash, expiryMonthOnly.hashCode);
    _$hash = $jc(_$hash, openedOn.hashCode);
    _$hash = $jc(_$hash, openedShelfLifeDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemUpdateData')
          ..add('itemId', itemId)
          ..add('expiryDate', expiryDate)
          ..add('expiryMonthOnly', expiryMonthOnly)
          ..add('openedOn', openedOn)
          ..add('openedShelfLifeDays', openedShelfLifeDays))
        .toString();
  }
}

class ItemUpdateDataBuilder
    implements Builder<ItemUpdateData, ItemUpdateDataBuilder> {
  _$ItemUpdateData? _$v;

  String? _itemId;
  String? get itemId => _$this._itemId;
  set itemId(String? itemId) => _$this._itemId = itemId;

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

  ItemUpdateDataBuilder() {
    ItemUpdateData._defaults(this);
  }

  ItemUpdateDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemId = $v.itemId;
      _expiryDate = $v.expiryDate;
      _expiryMonthOnly = $v.expiryMonthOnly;
      _openedOn = $v.openedOn;
      _openedShelfLifeDays = $v.openedShelfLifeDays;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemUpdateData other) {
    _$v = other as _$ItemUpdateData;
  }

  @override
  void update(void Function(ItemUpdateDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemUpdateData build() => _build();

  _$ItemUpdateData _build() {
    final _$result = _$v ??
        _$ItemUpdateData._(
          itemId: BuiltValueNullFieldError.checkNotNull(
              itemId, r'ItemUpdateData', 'itemId'),
          expiryDate: expiryDate,
          expiryMonthOnly: expiryMonthOnly,
          openedOn: openedOn,
          openedShelfLifeDays: openedShelfLifeDays,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
