// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_preview.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$InvitationPreview extends InvitationPreview {
  @override
  final String householdName;
  @override
  final String? invitedBy;
  @override
  final bool valid;

  factory _$InvitationPreview(
          [void Function(InvitationPreviewBuilder)? updates]) =>
      (InvitationPreviewBuilder()..update(updates))._build();

  _$InvitationPreview._(
      {required this.householdName, this.invitedBy, required this.valid})
      : super._();
  @override
  InvitationPreview rebuild(void Function(InvitationPreviewBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  InvitationPreviewBuilder toBuilder() =>
      InvitationPreviewBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is InvitationPreview &&
        householdName == other.householdName &&
        invitedBy == other.invitedBy &&
        valid == other.valid;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, householdName.hashCode);
    _$hash = $jc(_$hash, invitedBy.hashCode);
    _$hash = $jc(_$hash, valid.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'InvitationPreview')
          ..add('householdName', householdName)
          ..add('invitedBy', invitedBy)
          ..add('valid', valid))
        .toString();
  }
}

class InvitationPreviewBuilder
    implements Builder<InvitationPreview, InvitationPreviewBuilder> {
  _$InvitationPreview? _$v;

  String? _householdName;
  String? get householdName => _$this._householdName;
  set householdName(String? householdName) =>
      _$this._householdName = householdName;

  String? _invitedBy;
  String? get invitedBy => _$this._invitedBy;
  set invitedBy(String? invitedBy) => _$this._invitedBy = invitedBy;

  bool? _valid;
  bool? get valid => _$this._valid;
  set valid(bool? valid) => _$this._valid = valid;

  InvitationPreviewBuilder() {
    InvitationPreview._defaults(this);
  }

  InvitationPreviewBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _householdName = $v.householdName;
      _invitedBy = $v.invitedBy;
      _valid = $v.valid;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(InvitationPreview other) {
    _$v = other as _$InvitationPreview;
  }

  @override
  void update(void Function(InvitationPreviewBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  InvitationPreview build() => _build();

  _$InvitationPreview _build() {
    final _$result = _$v ??
        _$InvitationPreview._(
          householdName: BuiltValueNullFieldError.checkNotNull(
              householdName, r'InvitationPreview', 'householdName'),
          invitedBy: invitedBy,
          valid: BuiltValueNullFieldError.checkNotNull(
              valid, r'InvitationPreview', 'valid'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
