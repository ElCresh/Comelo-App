// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HouseholdUpdate extends HouseholdUpdate {
  @override
  final String name;

  factory _$HouseholdUpdate([void Function(HouseholdUpdateBuilder)? updates]) =>
      (HouseholdUpdateBuilder()..update(updates))._build();

  _$HouseholdUpdate._({required this.name}) : super._();
  @override
  HouseholdUpdate rebuild(void Function(HouseholdUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HouseholdUpdateBuilder toBuilder() => HouseholdUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HouseholdUpdate && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HouseholdUpdate')..add('name', name))
        .toString();
  }
}

class HouseholdUpdateBuilder
    implements Builder<HouseholdUpdate, HouseholdUpdateBuilder> {
  _$HouseholdUpdate? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  HouseholdUpdateBuilder() {
    HouseholdUpdate._defaults(this);
  }

  HouseholdUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HouseholdUpdate other) {
    _$v = other as _$HouseholdUpdate;
  }

  @override
  void update(void Function(HouseholdUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HouseholdUpdate build() => _build();

  _$HouseholdUpdate _build() {
    final _$result = _$v ??
        _$HouseholdUpdate._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'HouseholdUpdate', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
