// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_add_data_not_not.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemAddDataNotNot extends ItemAddDataNotNot {
  @override
  final String expiryDate;

  factory _$ItemAddDataNotNot(
          [void Function(ItemAddDataNotNotBuilder)? updates]) =>
      (ItemAddDataNotNotBuilder()..update(updates))._build();

  _$ItemAddDataNotNot._({required this.expiryDate}) : super._();
  @override
  ItemAddDataNotNot rebuild(void Function(ItemAddDataNotNotBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemAddDataNotNotBuilder toBuilder() =>
      ItemAddDataNotNotBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemAddDataNotNot && expiryDate == other.expiryDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expiryDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemAddDataNotNot')
          ..add('expiryDate', expiryDate))
        .toString();
  }
}

class ItemAddDataNotNotBuilder
    implements Builder<ItemAddDataNotNot, ItemAddDataNotNotBuilder> {
  _$ItemAddDataNotNot? _$v;

  String? _expiryDate;
  String? get expiryDate => _$this._expiryDate;
  set expiryDate(String? expiryDate) => _$this._expiryDate = expiryDate;

  ItemAddDataNotNotBuilder() {
    ItemAddDataNotNot._defaults(this);
  }

  ItemAddDataNotNotBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expiryDate = $v.expiryDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemAddDataNotNot other) {
    _$v = other as _$ItemAddDataNotNot;
  }

  @override
  void update(void Function(ItemAddDataNotNotBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemAddDataNotNot build() => _build();

  _$ItemAddDataNotNot _build() {
    final _$result = _$v ??
        _$ItemAddDataNotNot._(
          expiryDate: BuiltValueNullFieldError.checkNotNull(
              expiryDate, r'ItemAddDataNotNot', 'expiryDate'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
