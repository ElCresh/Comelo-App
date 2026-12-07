// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_response.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SyncResponse extends SyncResponse {
  @override
  final BuiltList<OperationResult> results;
  @override
  final SyncChanges changes;
  @override
  final int cursor;

  factory _$SyncResponse([void Function(SyncResponseBuilder)? updates]) =>
      (SyncResponseBuilder()..update(updates))._build();

  _$SyncResponse._(
      {required this.results, required this.changes, required this.cursor})
      : super._();
  @override
  SyncResponse rebuild(void Function(SyncResponseBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SyncResponseBuilder toBuilder() => SyncResponseBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SyncResponse &&
        results == other.results &&
        changes == other.changes &&
        cursor == other.cursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, results.hashCode);
    _$hash = $jc(_$hash, changes.hashCode);
    _$hash = $jc(_$hash, cursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SyncResponse')
          ..add('results', results)
          ..add('changes', changes)
          ..add('cursor', cursor))
        .toString();
  }
}

class SyncResponseBuilder
    implements Builder<SyncResponse, SyncResponseBuilder> {
  _$SyncResponse? _$v;

  ListBuilder<OperationResult>? _results;
  ListBuilder<OperationResult> get results =>
      _$this._results ??= ListBuilder<OperationResult>();
  set results(ListBuilder<OperationResult>? results) =>
      _$this._results = results;

  SyncChangesBuilder? _changes;
  SyncChangesBuilder get changes => _$this._changes ??= SyncChangesBuilder();
  set changes(SyncChangesBuilder? changes) => _$this._changes = changes;

  int? _cursor;
  int? get cursor => _$this._cursor;
  set cursor(int? cursor) => _$this._cursor = cursor;

  SyncResponseBuilder() {
    SyncResponse._defaults(this);
  }

  SyncResponseBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _results = $v.results.toBuilder();
      _changes = $v.changes.toBuilder();
      _cursor = $v.cursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SyncResponse other) {
    _$v = other as _$SyncResponse;
  }

  @override
  void update(void Function(SyncResponseBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SyncResponse build() => _build();

  _$SyncResponse _build() {
    _$SyncResponse _$result;
    try {
      _$result = _$v ??
          _$SyncResponse._(
            results: results.build(),
            changes: changes.build(),
            cursor: BuiltValueNullFieldError.checkNotNull(
                cursor, r'SyncResponse', 'cursor'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'results';
        results.build();
        _$failedField = 'changes';
        changes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SyncResponse', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
