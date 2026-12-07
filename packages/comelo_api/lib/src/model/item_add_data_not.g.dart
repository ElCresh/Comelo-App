// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_add_data_not.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ItemAddDataNot extends ItemAddDataNot {
  @override
  final JsonObject? expiryMonthOnly;

  factory _$ItemAddDataNot([void Function(ItemAddDataNotBuilder)? updates]) =>
      (ItemAddDataNotBuilder()..update(updates))._build();

  _$ItemAddDataNot._({this.expiryMonthOnly}) : super._();
  @override
  ItemAddDataNot rebuild(void Function(ItemAddDataNotBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemAddDataNotBuilder toBuilder() => ItemAddDataNotBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemAddDataNot && expiryMonthOnly == other.expiryMonthOnly;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expiryMonthOnly.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ItemAddDataNot')
          ..add('expiryMonthOnly', expiryMonthOnly))
        .toString();
  }
}

class ItemAddDataNotBuilder
    implements Builder<ItemAddDataNot, ItemAddDataNotBuilder> {
  _$ItemAddDataNot? _$v;

  JsonObject? _expiryMonthOnly;
  JsonObject? get expiryMonthOnly => _$this._expiryMonthOnly;
  set expiryMonthOnly(JsonObject? expiryMonthOnly) =>
      _$this._expiryMonthOnly = expiryMonthOnly;

  ItemAddDataNotBuilder() {
    ItemAddDataNot._defaults(this);
  }

  ItemAddDataNotBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expiryMonthOnly = $v.expiryMonthOnly;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ItemAddDataNot other) {
    _$v = other as _$ItemAddDataNot;
  }

  @override
  void update(void Function(ItemAddDataNotBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemAddDataNot build() => _build();

  _$ItemAddDataNot _build() {
    final _$result = _$v ??
        _$ItemAddDataNot._(
          expiryMonthOnly: expiryMonthOnly,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
