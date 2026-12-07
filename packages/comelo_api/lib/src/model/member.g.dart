// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Member extends Member {
  @override
  final int userId;
  @override
  final String name;
  @override
  final Role role;
  @override
  final DateTime joinedAt;

  factory _$Member([void Function(MemberBuilder)? updates]) =>
      (MemberBuilder()..update(updates))._build();

  _$Member._(
      {required this.userId,
      required this.name,
      required this.role,
      required this.joinedAt})
      : super._();
  @override
  Member rebuild(void Function(MemberBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberBuilder toBuilder() => MemberBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Member &&
        userId == other.userId &&
        name == other.name &&
        role == other.role &&
        joinedAt == other.joinedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, role.hashCode);
    _$hash = $jc(_$hash, joinedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Member')
          ..add('userId', userId)
          ..add('name', name)
          ..add('role', role)
          ..add('joinedAt', joinedAt))
        .toString();
  }
}

class MemberBuilder implements Builder<Member, MemberBuilder> {
  _$Member? _$v;

  int? _userId;
  int? get userId => _$this._userId;
  set userId(int? userId) => _$this._userId = userId;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  Role? _role;
  Role? get role => _$this._role;
  set role(Role? role) => _$this._role = role;

  DateTime? _joinedAt;
  DateTime? get joinedAt => _$this._joinedAt;
  set joinedAt(DateTime? joinedAt) => _$this._joinedAt = joinedAt;

  MemberBuilder() {
    Member._defaults(this);
  }

  MemberBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userId = $v.userId;
      _name = $v.name;
      _role = $v.role;
      _joinedAt = $v.joinedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Member other) {
    _$v = other as _$Member;
  }

  @override
  void update(void Function(MemberBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Member build() => _build();

  _$Member _build() {
    final _$result = _$v ??
        _$Member._(
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'Member', 'userId'),
          name: BuiltValueNullFieldError.checkNotNull(name, r'Member', 'name'),
          role: BuiltValueNullFieldError.checkNotNull(role, r'Member', 'role'),
          joinedAt: BuiltValueNullFieldError.checkNotNull(
              joinedAt, r'Member', 'joinedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
