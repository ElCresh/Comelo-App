// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_move_data.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemMoveData extends ItemMoveData {
  @override
  final String itemId;
  @override
  final int count;
  @override
  final String placeId;
  @override
  final String targetItemId;

  factory _$ItemMoveData([void Function(ItemMoveDataBuilder)? updates]) =>
      (ItemMoveDataBuilder()..update(updates))._build();

  _$ItemMoveData._(
      {required this.itemId,
      required this.count,
      required this.placeId,
      required this.targetItemId})
      : super._();
  @override
  ItemMoveData rebuild(void Function(ItemMoveDataBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemMoveDataBuilder toBuilder() => ItemMoveDataBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemMoveData &&
        itemId == other.itemId &&
        count == other.count &&
        placeId == other.placeId &&
        targetItemId == other.targetItemId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, itemId.hashCode);
    _$hash = $jc(_$hash, count.hashCode);
    _$hash = $jc(_$hash, placeId.hashCode);
    _$hash = $jc(_$hash, targetItemId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemMoveData')
          ..add('itemId', itemId)
          ..add('count', count)
          ..add('placeId', placeId)
          ..add('targetItemId', targetItemId))
        .toString();
  }
}

class ItemMoveDataBuilder
    implements Builder<ItemMoveData, ItemMoveDataBuilder> {
  _$ItemMoveData? _$v;

  String? _itemId;
  String? get itemId => _$this._itemId;
  set itemId(String? itemId) => _$this._itemId = itemId;

  int? _count;
  int? get count => _$this._count;
  set count(int? count) => _$this._count = count;

  String? _placeId;
  String? get placeId => _$this._placeId;
  set placeId(String? placeId) => _$this._placeId = placeId;

  String? _targetItemId;
  String? get targetItemId => _$this._targetItemId;
  set targetItemId(String? targetItemId) => _$this._targetItemId = targetItemId;

  ItemMoveDataBuilder() {
    ItemMoveData._defaults(this);
  }

  ItemMoveDataBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _itemId = $v.itemId;
      _count = $v.count;
      _placeId = $v.placeId;
      _targetItemId = $v.targetItemId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemMoveData other) {
    _$v = other as _$ItemMoveData;
  }

  @override
  void update(void Function(ItemMoveDataBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemMoveData build() => _build();

  _$ItemMoveData _build() {
    final _$result = _$v ??
        _$ItemMoveData._(
          itemId: BuiltValueNullFieldError.checkNotNull(
              itemId, r'ItemMoveData', 'itemId'),
          count: BuiltValueNullFieldError.checkNotNull(
              count, r'ItemMoveData', 'count'),
          placeId: BuiltValueNullFieldError.checkNotNull(
              placeId, r'ItemMoveData', 'placeId'),
          targetItemId: BuiltValueNullFieldError.checkNotNull(
              targetItemId, r'ItemMoveData', 'targetItemId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
