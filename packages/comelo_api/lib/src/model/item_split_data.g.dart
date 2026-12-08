// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_split_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemSplitData extends ItemSplitData {
  @override
  final String itemId;
  @override
  final int unitsPerPackage;
  @override
  final String newItemId;

  factory _$ItemSplitData([void Function(ItemSplitDataBuilder)? updates]) =>
      (ItemSplitDataBuilder()..update(updates))._build();

  _$ItemSplitData._(
      {required this.itemId,
      required this.unitsPerPackage,
      required this.newItemId})
      : super._();
  @override
  ItemSplitData rebuild(void Function(ItemSplitDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemSplitDataBuilder toBuilder() => ItemSplitDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemSplitData &&
        itemId == other.itemId &&
        unitsPerPackage == other.unitsPerPackage &&
        newItemId == other.newItemId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemId.hashCode);
    _$hash = $jc(_$hash, unitsPerPackage.hashCode);
    _$hash = $jc(_$hash, newItemId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemSplitData')
          ..add('itemId', itemId)
          ..add('unitsPerPackage', unitsPerPackage)
          ..add('newItemId', newItemId))
        .toString();
  }
}

class ItemSplitDataBuilder
    implements Builder<ItemSplitData, ItemSplitDataBuilder> {
  _$ItemSplitData? _$v;

  String? _itemId;
  String? get itemId => _$this._itemId;
  set itemId(String? itemId) => _$this._itemId = itemId;

  int? _unitsPerPackage;
  int? get unitsPerPackage => _$this._unitsPerPackage;
  set unitsPerPackage(int? unitsPerPackage) =>
      _$this._unitsPerPackage = unitsPerPackage;

  String? _newItemId;
  String? get newItemId => _$this._newItemId;
  set newItemId(String? newItemId) => _$this._newItemId = newItemId;

  ItemSplitDataBuilder() {
    ItemSplitData._defaults(this);
  }

  ItemSplitDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemId = $v.itemId;
      _unitsPerPackage = $v.unitsPerPackage;
      _newItemId = $v.newItemId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemSplitData other) {
    _$v = other as _$ItemSplitData;
  }

  @override
  void update(void Function(ItemSplitDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemSplitData build() => _build();

  _$ItemSplitData _build() {
    final _$result = _$v ??
        _$ItemSplitData._(
          itemId: BuiltValueNullFieldError.checkNotNull(
              itemId, r'ItemSplitData', 'itemId'),
          unitsPerPackage: BuiltValueNullFieldError.checkNotNull(
              unitsPerPackage, r'ItemSplitData', 'unitsPerPackage'),
          newItemId: BuiltValueNullFieldError.checkNotNull(
              newItemId, r'ItemSplitData', 'newItemId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
