// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HouseholdCreate extends HouseholdCreate {
  @override
  final String name;

  factory _$HouseholdCreate([void Function(HouseholdCreateBuilder)? updates]) =>
      (HouseholdCreateBuilder()..update(updates))._build();

  _$HouseholdCreate._({required this.name}) : super._();
  @override
  HouseholdCreate rebuild(void Function(HouseholdCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HouseholdCreateBuilder toBuilder() => HouseholdCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HouseholdCreate && name == other.name;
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
    return (newBuiltValueToStringHelper(r'HouseholdCreate')..add('name', name))
        .toString();
  }
}

class HouseholdCreateBuilder
    implements Builder<HouseholdCreate, HouseholdCreateBuilder> {
  _$HouseholdCreate? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  HouseholdCreateBuilder() {
    HouseholdCreate._defaults(this);
  }

  HouseholdCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HouseholdCreate other) {
    _$v = other as _$HouseholdCreate;
  }

  @override
  void update(void Function(HouseholdCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HouseholdCreate build() => _build();

  _$HouseholdCreate _build() {
    final _$result = _$v ??
        _$HouseholdCreate._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'HouseholdCreate', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
