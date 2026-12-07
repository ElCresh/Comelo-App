// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'membership_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MembershipUpdate extends MembershipUpdate {
  @override
  final bool notificationsMuted;

  factory _$MembershipUpdate(
          [void Function(MembershipUpdateBuilder)? updates]) =>
      (MembershipUpdateBuilder()..update(updates))._build();

  _$MembershipUpdate._({required this.notificationsMuted}) : super._();
  @override
  MembershipUpdate rebuild(void Function(MembershipUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MembershipUpdateBuilder toBuilder() =>
      MembershipUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MembershipUpdate &&
        notificationsMuted == other.notificationsMuted;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, notificationsMuted.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MembershipUpdate')
          ..add('notificationsMuted', notificationsMuted))
        .toString();
  }
}

class MembershipUpdateBuilder
    implements Builder<MembershipUpdate, MembershipUpdateBuilder> {
  _$MembershipUpdate? _$v;

  bool? _notificationsMuted;
  bool? get notificationsMuted => _$this._notificationsMuted;
  set notificationsMuted(bool? notificationsMuted) =>
      _$this._notificationsMuted = notificationsMuted;

  MembershipUpdateBuilder() {
    MembershipUpdate._defaults(this);
  }

  MembershipUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _notificationsMuted = $v.notificationsMuted;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MembershipUpdate other) {
    _$v = other as _$MembershipUpdate;
  }

  @override
  void update(void Function(MembershipUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MembershipUpdate build() => _build();

  _$MembershipUpdate _build() {
    final _$result = _$v ??
        _$MembershipUpdate._(
          notificationsMuted: BuiltValueNullFieldError.checkNotNull(
              notificationsMuted, r'MembershipUpdate', 'notificationsMuted'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
