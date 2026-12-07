// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_open_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemOpenData extends ItemOpenData {
  @override
  final String itemId;
  @override
  final String newItemId;
  @override
  final Date openedOn;
  @override
  final int? openedShelfLifeDays;

  factory _$ItemOpenData([void Function(ItemOpenDataBuilder)? updates]) =>
      (ItemOpenDataBuilder()..update(updates))._build();

  _$ItemOpenData._(
      {required this.itemId,
      required this.newItemId,
      required this.openedOn,
      this.openedShelfLifeDays})
      : super._();
  @override
  ItemOpenData rebuild(void Function(ItemOpenDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemOpenDataBuilder toBuilder() => ItemOpenDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemOpenData &&
        itemId == other.itemId &&
        newItemId == other.newItemId &&
        openedOn == other.openedOn &&
        openedShelfLifeDays == other.openedShelfLifeDays;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemId.hashCode);
    _$hash = $jc(_$hash, newItemId.hashCode);
    _$hash = $jc(_$hash, openedOn.hashCode);
    _$hash = $jc(_$hash, openedShelfLifeDays.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemOpenData')
          ..add('itemId', itemId)
          ..add('newItemId', newItemId)
          ..add('openedOn', openedOn)
          ..add('openedShelfLifeDays', openedShelfLifeDays))
        .toString();
  }
}

class ItemOpenDataBuilder
    implements Builder<ItemOpenData, ItemOpenDataBuilder> {
  _$ItemOpenData? _$v;

  String? _itemId;
  String? get itemId => _$this._itemId;
  set itemId(String? itemId) => _$this._itemId = itemId;

  String? _newItemId;
  String? get newItemId => _$this._newItemId;
  set newItemId(String? newItemId) => _$this._newItemId = newItemId;

  Date? _openedOn;
  Date? get openedOn => _$this._openedOn;
  set openedOn(Date? openedOn) => _$this._openedOn = openedOn;

  int? _openedShelfLifeDays;
  int? get openedShelfLifeDays => _$this._openedShelfLifeDays;
  set openedShelfLifeDays(int? openedShelfLifeDays) =>
      _$this._openedShelfLifeDays = openedShelfLifeDays;

  ItemOpenDataBuilder() {
    ItemOpenData._defaults(this);
  }

  ItemOpenDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemId = $v.itemId;
      _newItemId = $v.newItemId;
      _openedOn = $v.openedOn;
      _openedShelfLifeDays = $v.openedShelfLifeDays;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemOpenData other) {
    _$v = other as _$ItemOpenData;
  }

  @override
  void update(void Function(ItemOpenDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemOpenData build() => _build();

  _$ItemOpenData _build() {
    final _$result = _$v ??
        _$ItemOpenData._(
          itemId: BuiltValueNullFieldError.checkNotNull(
              itemId, r'ItemOpenData', 'itemId'),
          newItemId: BuiltValueNullFieldError.checkNotNull(
              newItemId, r'ItemOpenData', 'newItemId'),
          openedOn: BuiltValueNullFieldError.checkNotNull(
              openedOn, r'ItemOpenData', 'openedOn'),
          openedShelfLifeDays: openedShelfLifeDays,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
