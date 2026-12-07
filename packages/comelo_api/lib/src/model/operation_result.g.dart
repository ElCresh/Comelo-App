// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OperationResultStatusEnum _$operationResultStatusEnum_applied =
    const OperationResultStatusEnum._('applied');
const OperationResultStatusEnum _$operationResultStatusEnum_reduced =
    const OperationResultStatusEnum._('reduced');
const OperationResultStatusEnum _$operationResultStatusEnum_rejected =
    const OperationResultStatusEnum._('rejected');
const OperationResultStatusEnum _$operationResultStatusEnum_duplicate =
    const OperationResultStatusEnum._('duplicate');
const OperationResultStatusEnum
    _$operationResultStatusEnum_unknownDefaultOpenApi =
    const OperationResultStatusEnum._('unknownDefaultOpenApi');

OperationResultStatusEnum _$operationResultStatusEnumValueOf(String name) {
  switch (name) {
    case 'applied':
      return _$operationResultStatusEnum_applied;
    case 'reduced':
      return _$operationResultStatusEnum_reduced;
    case 'rejected':
      return _$operationResultStatusEnum_rejected;
    case 'duplicate':
      return _$operationResultStatusEnum_duplicate;
    case 'unknownDefaultOpenApi':
      return _$operationResultStatusEnum_unknownDefaultOpenApi;
    default:
      return _$operationResultStatusEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<OperationResultStatusEnum> _$operationResultStatusEnumValues =
    BuiltSet<OperationResultStatusEnum>(const <OperationResultStatusEnum>[
  _$operationResultStatusEnum_applied,
  _$operationResultStatusEnum_reduced,
  _$operationResultStatusEnum_rejected,
  _$operationResultStatusEnum_duplicate,
  _$operationResultStatusEnum_unknownDefaultOpenApi,
]);

Serializer<OperationResultStatusEnum> _$operationResultStatusEnumSerializer =
    _$OperationResultStatusEnumSerializer();

class _$OperationResultStatusEnumSerializer
    implements PrimitiveSerializer<OperationResultStatusEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'applied': 'applied',
    'reduced': 'reduced',
    'rejected': 'rejected',
    'duplicate': 'duplicate',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'applied': 'applied',
    'reduced': 'reduced',
    'rejected': 'rejected',
    'duplicate': 'duplicate',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[OperationResultStatusEnum];
  @override
  final String wireName = 'OperationResultStatusEnum';

  @override
  Object serialize(Serializers serializers, OperationResultStatusEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OperationResultStatusEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OperationResultStatusEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$OperationResult extends OperationResult {
  @override
  final String operationId;
  @override
  final OperationResultStatusEnum status;
  @override
  final OperationReason? reason;

  factory _$OperationResult([void Function(OperationResultBuilder)? updates]) =>
      (OperationResultBuilder()..update(updates))._build();

  _$OperationResult._(
      {required this.operationId, required this.status, this.reason})
      : super._();
  @override
  OperationResult rebuild(void Function(OperationResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OperationResultBuilder toBuilder() => OperationResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OperationResult &&
        operationId == other.operationId &&
        status == other.status &&
        reason == other.reason;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, operationId.hashCode);
    _$hash = $jc(_$hash, status.hashCode);
    _$hash = $jc(_$hash, reason.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OperationResult')
          ..add('operationId', operationId)
          ..add('status', status)
          ..add('reason', reason))
        .toString();
  }
}

class OperationResultBuilder
    implements Builder<OperationResult, OperationResultBuilder> {
  _$OperationResult? _$v;

  String? _operationId;
  String? get operationId => _$this._operationId;
  set operationId(String? operationId) => _$this._operationId = operationId;

  OperationResultStatusEnum? _status;
  OperationResultStatusEnum? get status => _$this._status;
  set status(OperationResultStatusEnum? status) => _$this._status = status;

  OperationReason? _reason;
  OperationReason? get reason => _$this._reason;
  set reason(OperationReason? reason) => _$this._reason = reason;

  OperationResultBuilder() {
    OperationResult._defaults(this);
  }

  OperationResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _operationId = $v.operationId;
      _status = $v.status;
      _reason = $v.reason;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OperationResult other) {
    _$v = other as _$OperationResult;
  }

  @override
  void update(void Function(OperationResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OperationResult build() => _build();

  _$OperationResult _build() {
    final _$result = _$v ??
        _$OperationResult._(
          operationId: BuiltValueNullFieldError.checkNotNull(
              operationId, r'OperationResult', 'operationId'),
          status: BuiltValueNullFieldError.checkNotNull(
              status, r'OperationResult', 'status'),
          reason: reason,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
