// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'owner_transfer.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OwnerTransfer extends OwnerTransfer {
  @override
  final int userId;

  factory _$OwnerTransfer([void Function(OwnerTransferBuilder)? updates]) =>
      (OwnerTransferBuilder()..update(updates))._build();

  _$OwnerTransfer._({required this.userId}) : super._();
  @override
  OwnerTransfer rebuild(void Function(OwnerTransferBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OwnerTransferBuilder toBuilder() => OwnerTransferBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OwnerTransfer && userId == other.userId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, userId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OwnerTransfer')
          ..add('userId', userId))
        .toString();
  }
}

class OwnerTransferBuilder
    implements Builder<OwnerTransfer, OwnerTransferBuilder> {
  _$OwnerTransfer? _$v;

  int? _userId;
  int? get userId => _$this._userId;
  set userId(int? userId) => _$this._userId = userId;

  OwnerTransferBuilder() {
    OwnerTransfer._defaults(this);
  }

  OwnerTransferBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _userId = $v.userId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OwnerTransfer other) {
    _$v = other as _$OwnerTransfer;
  }

  @override
  void update(void Function(OwnerTransferBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OwnerTransfer build() => _build();

  _$OwnerTransfer _build() {
    final _$result = _$v ??
        _$OwnerTransfer._(
          userId: BuiltValueNullFieldError.checkNotNull(
              userId, r'OwnerTransfer', 'userId'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
