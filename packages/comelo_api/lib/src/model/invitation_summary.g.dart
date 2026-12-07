// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationSummary extends InvitationSummary {
  @override
  final String id;
  @override
  final DateTime expiresAt;

  factory _$InvitationSummary(
          [void Function(InvitationSummaryBuilder)? updates]) =>
      (InvitationSummaryBuilder()..update(updates))._build();

  _$InvitationSummary._({required this.id, required this.expiresAt})
      : super._();
  @override
  InvitationSummary rebuild(void Function(InvitationSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationSummaryBuilder toBuilder() =>
      InvitationSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationSummary &&
        id == other.id &&
        expiresAt == other.expiresAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, expiresAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationSummary')
          ..add('id', id)
          ..add('expiresAt', expiresAt))
        .toString();
  }
}

class InvitationSummaryBuilder
    implements Builder<InvitationSummary, InvitationSummaryBuilder> {
  _$InvitationSummary? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  DateTime? _expiresAt;
  DateTime? get expiresAt => _$this._expiresAt;
  set expiresAt(DateTime? expiresAt) => _$this._expiresAt = expiresAt;

  InvitationSummaryBuilder() {
    InvitationSummary._defaults(this);
  }

  InvitationSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _expiresAt = $v.expiresAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationSummary other) {
    _$v = other as _$InvitationSummary;
  }

  @override
  void update(void Function(InvitationSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationSummary build() => _build();

  _$InvitationSummary _build() {
    final _$result = _$v ??
        _$InvitationSummary._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'InvitationSummary', 'id'),
          expiresAt: BuiltValueNullFieldError.checkNotNull(
              expiresAt, r'InvitationSummary', 'expiresAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
