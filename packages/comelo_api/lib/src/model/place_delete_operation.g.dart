// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_delete_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PlaceDeleteOperationTypeEnum
    _$placeDeleteOperationTypeEnum_placePeriodDelete =
    const PlaceDeleteOperationTypeEnum._('placePeriodDelete');
const PlaceDeleteOperationTypeEnum
    _$placeDeleteOperationTypeEnum_unknownDefaultOpenApi =
    const PlaceDeleteOperationTypeEnum._('unknownDefaultOpenApi');

PlaceDeleteOperationTypeEnum _$placeDeleteOperationTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'placePeriodDelete':
      return _$placeDeleteOperationTypeEnum_placePeriodDelete;
    case 'unknownDefaultOpenApi':
      return _$placeDeleteOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$placeDeleteOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<PlaceDeleteOperationTypeEnum>
    _$placeDeleteOperationTypeEnumValues =
    BuiltSet<PlaceDeleteOperationTypeEnum>(const <PlaceDeleteOperationTypeEnum>[
  _$placeDeleteOperationTypeEnum_placePeriodDelete,
  _$placeDeleteOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<PlaceDeleteOperationTypeEnum>
    _$placeDeleteOperationTypeEnumSerializer =
    _$PlaceDeleteOperationTypeEnumSerializer();

class _$PlaceDeleteOperationTypeEnumSerializer
    implements PrimitiveSerializer<PlaceDeleteOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'placePeriodDelete': 'place.delete',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'place.delete': 'placePeriodDelete',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[PlaceDeleteOperationTypeEnum];
  @override
  final String wireName = 'PlaceDeleteOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, PlaceDeleteOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PlaceDeleteOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PlaceDeleteOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PlaceDeleteOperation extends PlaceDeleteOperation {
  @override
  final String id;
  @override
  final PlaceDeleteOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final PlaceDeleteData data;

  factory _$PlaceDeleteOperation(
          [void Function(PlaceDeleteOperationBuilder)? updates]) =>
      (PlaceDeleteOperationBuilder()..update(updates))._build();

  _$PlaceDeleteOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  PlaceDeleteOperation rebuild(
          void Function(PlaceDeleteOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceDeleteOperationBuilder toBuilder() =>
      PlaceDeleteOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceDeleteOperation &&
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
    return (newBuiltValueToStringHelper(r'PlaceDeleteOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class PlaceDeleteOperationBuilder
    implements Builder<PlaceDeleteOperation, PlaceDeleteOperationBuilder> {
  _$PlaceDeleteOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  PlaceDeleteOperationTypeEnum? _type;
  PlaceDeleteOperationTypeEnum? get type => _$this._type;
  set type(PlaceDeleteOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  PlaceDeleteDataBuilder? _data;
  PlaceDeleteDataBuilder get data => _$this._data ??= PlaceDeleteDataBuilder();
  set data(PlaceDeleteDataBuilder? data) => _$this._data = data;

  PlaceDeleteOperationBuilder() {
    PlaceDeleteOperation._defaults(this);
  }

  PlaceDeleteOperationBuilder get _$this {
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
  void replace(PlaceDeleteOperation other) {
    _$v = other as _$PlaceDeleteOperation;
  }

  @override
  void update(void Function(PlaceDeleteOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceDeleteOperation build() => _build();

  _$PlaceDeleteOperation _build() {
    _$PlaceDeleteOperation _$result;
    try {
      _$result = _$v ??
          _$PlaceDeleteOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'PlaceDeleteOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'PlaceDeleteOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'PlaceDeleteOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PlaceDeleteOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
