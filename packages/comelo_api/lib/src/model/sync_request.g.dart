// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SyncRequest extends SyncRequest {
  @override
  final int cursor;
  @override
  final BuiltList<OperationEnvelope> operations;

  factory _$SyncRequest([void Function(SyncRequestBuilder)? updates]) =>
      (SyncRequestBuilder()..update(updates))._build();

  _$SyncRequest._({required this.cursor, required this.operations}) : super._();
  @override
  SyncRequest rebuild(void Function(SyncRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SyncRequestBuilder toBuilder() => SyncRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncRequest &&
        cursor == other.cursor &&
        operations == other.operations;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, cursor.hashCode);
    _$hash = $jc(_$hash, operations.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SyncRequest')
          ..add('cursor', cursor)
          ..add('operations', operations))
        .toString();
  }
}

class SyncRequestBuilder implements Builder<SyncRequest, SyncRequestBuilder> {
  _$SyncRequest? _$v;

  int? _cursor;
  int? get cursor => _$this._cursor;
  set cursor(int? cursor) => _$this._cursor = cursor;

  ListBuilder<OperationEnvelope>? _operations;
  ListBuilder<OperationEnvelope> get operations =>
      _$this._operations ??= ListBuilder<OperationEnvelope>();
  set operations(ListBuilder<OperationEnvelope>? operations) =>
      _$this._operations = operations;

  SyncRequestBuilder() {
    SyncRequest._defaults(this);
  }

  SyncRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _cursor = $v.cursor;
      _operations = $v.operations.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncRequest other) {
    _$v = other as _$SyncRequest;
  }

  @override
  void update(void Function(SyncRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SyncRequest build() => _build();

  _$SyncRequest _build() {
    _$SyncRequest _$result;
    try {
      _$result = _$v ??
          _$SyncRequest._(
            cursor: BuiltValueNullFieldError.checkNotNull(
                cursor, r'SyncRequest', 'cursor'),
            operations: operations.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'operations';
        operations.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SyncRequest', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
