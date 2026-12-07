// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation_envelope.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OperationEnvelope extends OperationEnvelope {
  @override
  final String id;
  @override
  final String type;
  @override
  final DateTime occurredAt;
  @override
  final JsonObject? data;

  factory _$OperationEnvelope(
          [void Function(OperationEnvelopeBuilder)? updates]) =>
      (OperationEnvelopeBuilder()..update(updates))._build();

  _$OperationEnvelope._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      this.data})
      : super._();
  @override
  OperationEnvelope rebuild(void Function(OperationEnvelopeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OperationEnvelopeBuilder toBuilder() =>
      OperationEnvelopeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OperationEnvelope &&
        id == other.id &&
        type == other.type &&
        occurredAt == other.occurredAt &&
        data == other.data;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, data.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OperationEnvelope')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class OperationEnvelopeBuilder
    implements Builder<OperationEnvelope, OperationEnvelopeBuilder> {
  _$OperationEnvelope? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _type;
  String? get type => _$this._type;
  set type(String? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  JsonObject? _data;
  JsonObject? get data => _$this._data;
  set data(JsonObject? data) => _$this._data = data;

  OperationEnvelopeBuilder() {
    OperationEnvelope._defaults(this);
  }

  OperationEnvelopeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _occurredAt = $v.occurredAt;
      _data = $v.data;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OperationEnvelope other) {
    _$v = other as _$OperationEnvelope;
  }

  @override
  void update(void Function(OperationEnvelopeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OperationEnvelope build() => _build();

  _$OperationEnvelope _build() {
    final _$result = _$v ??
        _$OperationEnvelope._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'OperationEnvelope', 'id'),
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'OperationEnvelope', 'type'),
          occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt, r'OperationEnvelope', 'occurredAt'),
          data: data,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
