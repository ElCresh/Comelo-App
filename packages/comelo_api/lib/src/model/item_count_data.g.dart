// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_count_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemCountData extends ItemCountData {
  @override
  final String itemId;
  @override
  final int count;

  factory _$ItemCountData([void Function(ItemCountDataBuilder)? updates]) =>
      (ItemCountDataBuilder()..update(updates))._build();

  _$ItemCountData._({required this.itemId, required this.count}) : super._();
  @override
  ItemCountData rebuild(void Function(ItemCountDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemCountDataBuilder toBuilder() => ItemCountDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemCountData &&
        itemId == other.itemId &&
        count == other.count;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemId.hashCode);
    _$hash = $jc(_$hash, count.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemCountData')
          ..add('itemId', itemId)
          ..add('count', count))
        .toString();
  }
}

class ItemCountDataBuilder
    implements Builder<ItemCountData, ItemCountDataBuilder> {
  _$ItemCountData? _$v;

  String? _itemId;
  String? get itemId => _$this._itemId;
  set itemId(String? itemId) => _$this._itemId = itemId;

  int? _count;
  int? get count => _$this._count;
  set count(int? count) => _$this._count = count;

  ItemCountDataBuilder() {
    ItemCountData._defaults(this);
  }

  ItemCountDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemId = $v.itemId;
      _count = $v.count;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemCountData other) {
    _$v = other as _$ItemCountData;
  }

  @override
  void update(void Function(ItemCountDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemCountData build() => _build();

  _$ItemCountData _build() {
    final _$result = _$v ??
        _$ItemCountData._(
          itemId: BuiltValueNullFieldError.checkNotNull(
              itemId, r'ItemCountData', 'itemId'),
          count: BuiltValueNullFieldError.checkNotNull(
              count, r'ItemCountData', 'count'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
