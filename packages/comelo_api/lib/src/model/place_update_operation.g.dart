// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_update_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PlaceUpdateOperationTypeEnum
    _$placeUpdateOperationTypeEnum_placePeriodUpdate =
    const PlaceUpdateOperationTypeEnum._('placePeriodUpdate');
const PlaceUpdateOperationTypeEnum
    _$placeUpdateOperationTypeEnum_unknownDefaultOpenApi =
    const PlaceUpdateOperationTypeEnum._('unknownDefaultOpenApi');

PlaceUpdateOperationTypeEnum _$placeUpdateOperationTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'placePeriodUpdate':
      return _$placeUpdateOperationTypeEnum_placePeriodUpdate;
    case 'unknownDefaultOpenApi':
      return _$placeUpdateOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$placeUpdateOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<PlaceUpdateOperationTypeEnum>
    _$placeUpdateOperationTypeEnumValues =
    BuiltSet<PlaceUpdateOperationTypeEnum>(const <PlaceUpdateOperationTypeEnum>[
  _$placeUpdateOperationTypeEnum_placePeriodUpdate,
  _$placeUpdateOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<PlaceUpdateOperationTypeEnum>
    _$placeUpdateOperationTypeEnumSerializer =
    _$PlaceUpdateOperationTypeEnumSerializer();

class _$PlaceUpdateOperationTypeEnumSerializer
    implements PrimitiveSerializer<PlaceUpdateOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'placePeriodUpdate': 'place.update',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'place.update': 'placePeriodUpdate',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[PlaceUpdateOperationTypeEnum];
  @override
  final String wireName = 'PlaceUpdateOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, PlaceUpdateOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PlaceUpdateOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PlaceUpdateOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PlaceUpdateOperation extends PlaceUpdateOperation {
  @override
  final String id;
  @override
  final PlaceUpdateOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final PlaceUpdateData data;

  factory _$PlaceUpdateOperation(
          [void Function(PlaceUpdateOperationBuilder)? updates]) =>
      (PlaceUpdateOperationBuilder()..update(updates))._build();

  _$PlaceUpdateOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  PlaceUpdateOperation rebuild(
          void Function(PlaceUpdateOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceUpdateOperationBuilder toBuilder() =>
      PlaceUpdateOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceUpdateOperation &&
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
    return (newBuiltValueToStringHelper(r'PlaceUpdateOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class PlaceUpdateOperationBuilder
    implements Builder<PlaceUpdateOperation, PlaceUpdateOperationBuilder> {
  _$PlaceUpdateOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  PlaceUpdateOperationTypeEnum? _type;
  PlaceUpdateOperationTypeEnum? get type => _$this._type;
  set type(PlaceUpdateOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  PlaceUpdateDataBuilder? _data;
  PlaceUpdateDataBuilder get data => _$this._data ??= PlaceUpdateDataBuilder();
  set data(PlaceUpdateDataBuilder? data) => _$this._data = data;

  PlaceUpdateOperationBuilder() {
    PlaceUpdateOperation._defaults(this);
  }

  PlaceUpdateOperationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _occurredAt = $v.occurredAt;
      _data = $v.data.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PlaceUpdateOperation other) {
    _$v = other as _$PlaceUpdateOperation;
  }

  @override
  void update(void Function(PlaceUpdateOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceUpdateOperation build() => _build();

  _$PlaceUpdateOperation _build() {
    _$PlaceUpdateOperation _$result;
    try {
      _$result = _$v ??
          _$PlaceUpdateOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'PlaceUpdateOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'PlaceUpdateOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'PlaceUpdateOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PlaceUpdateOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
