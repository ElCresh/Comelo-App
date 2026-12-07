// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$HouseholdSummary extends HouseholdSummary {
  @override
  final String id;
  @override
  final String name;
  @override
  final Role role;
  @override
  final bool notificationsMuted;
  @override
  final int memberCount;

  factory _$HouseholdSummary(
          [void Function(HouseholdSummaryBuilder)? updates]) =>
      (HouseholdSummaryBuilder()..update(updates))._build();

  _$HouseholdSummary._(
      {required this.id,
      required this.name,
      required this.role,
      required this.notificationsMuted,
      required this.memberCount})
      : super._();
  @override
  HouseholdSummary rebuild(void Function(HouseholdSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  HouseholdSummaryBuilder toBuilder() =>
      HouseholdSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is HouseholdSummary &&
        id == other.id &&
        name == other.name &&
        role == other.role &&
        notificationsMuted == other.notificationsMuted &&
        memberCount == other.memberCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, notificationsMuted.hashCode);
    _$hash = $jc(_$hash, memberCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'HouseholdSummary')
          ..add('id', id)
          ..add('name', name)
          ..add('role', role)
          ..add('notificationsMuted', notificationsMuted)
          ..add('memberCount', memberCount))
        .toString();
  }
}

class HouseholdSummaryBuilder
    implements Builder<HouseholdSummary, HouseholdSummaryBuilder> {
  _$HouseholdSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  Role? _role;
  Role? get role => _$this._role;
  set role(Role? role) => _$this._role = role;

  bool? _notificationsMuted;
  bool? get notificationsMuted => _$this._notificationsMuted;
  set notificationsMuted(bool? notificationsMuted) =>
      _$this._notificationsMuted = notificationsMuted;

  int? _memberCount;
  int? get memberCount => _$this._memberCount;
  set memberCount(int? memberCount) => _$this._memberCount = memberCount;

  HouseholdSummaryBuilder() {
    HouseholdSummary._defaults(this);
  }

  HouseholdSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _role = $v.role;
      _notificationsMuted = $v.notificationsMuted;
      _memberCount = $v.memberCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(HouseholdSummary other) {
    _$v = other as _$HouseholdSummary;
  }

  @override
  void update(void Function(HouseholdSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  HouseholdSummary build() => _build();

  _$HouseholdSummary _build() {
    final _$result = _$v ??
        _$HouseholdSummary._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'HouseholdSummary', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'HouseholdSummary', 'name'),
          role: BuiltValueNullFieldError.checkNotNull(
              role, r'HouseholdSummary', 'role'),
          notificationsMuted: BuiltValueNullFieldError.checkNotNull(
              notificationsMuted, r'HouseholdSummary', 'notificationsMuted'),
          memberCount: BuiltValueNullFieldError.checkNotNull(
              memberCount, r'HouseholdSummary', 'memberCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
