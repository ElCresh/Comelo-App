// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_create_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const PlaceCreateOperationTypeEnum
    _$placeCreateOperationTypeEnum_placePeriodCreate =
    const PlaceCreateOperationTypeEnum._('placePeriodCreate');
const PlaceCreateOperationTypeEnum
    _$placeCreateOperationTypeEnum_unknownDefaultOpenApi =
    const PlaceCreateOperationTypeEnum._('unknownDefaultOpenApi');

PlaceCreateOperationTypeEnum _$placeCreateOperationTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'placePeriodCreate':
      return _$placeCreateOperationTypeEnum_placePeriodCreate;
    case 'unknownDefaultOpenApi':
      return _$placeCreateOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$placeCreateOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<PlaceCreateOperationTypeEnum>
    _$placeCreateOperationTypeEnumValues =
    BuiltSet<PlaceCreateOperationTypeEnum>(const <PlaceCreateOperationTypeEnum>[
  _$placeCreateOperationTypeEnum_placePeriodCreate,
  _$placeCreateOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<PlaceCreateOperationTypeEnum>
    _$placeCreateOperationTypeEnumSerializer =
    _$PlaceCreateOperationTypeEnumSerializer();

class _$PlaceCreateOperationTypeEnumSerializer
    implements PrimitiveSerializer<PlaceCreateOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'placePeriodCreate': 'place.create',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'place.create': 'placePeriodCreate',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[PlaceCreateOperationTypeEnum];
  @override
  final String wireName = 'PlaceCreateOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, PlaceCreateOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  PlaceCreateOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      PlaceCreateOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$PlaceCreateOperation extends PlaceCreateOperation {
  @override
  final String id;
  @override
  final PlaceCreateOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final PlaceCreateData data;

  factory _$PlaceCreateOperation(
          [void Function(PlaceCreateOperationBuilder)? updates]) =>
      (PlaceCreateOperationBuilder()..update(updates))._build();

  _$PlaceCreateOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  PlaceCreateOperation rebuild(
          void Function(PlaceCreateOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PlaceCreateOperationBuilder toBuilder() =>
      PlaceCreateOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PlaceCreateOperation &&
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
    return (newBuiltValueToStringHelper(r'PlaceCreateOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class PlaceCreateOperationBuilder
    implements Builder<PlaceCreateOperation, PlaceCreateOperationBuilder> {
  _$PlaceCreateOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  PlaceCreateOperationTypeEnum? _type;
  PlaceCreateOperationTypeEnum? get type => _$this._type;
  set type(PlaceCreateOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  PlaceCreateDataBuilder? _data;
  PlaceCreateDataBuilder get data => _$this._data ??= PlaceCreateDataBuilder();
  set data(PlaceCreateDataBuilder? data) => _$this._data = data;

  PlaceCreateOperationBuilder() {
    PlaceCreateOperation._defaults(this);
  }

  PlaceCreateOperationBuilder get _$this {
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
  void replace(PlaceCreateOperation other) {
    _$v = other as _$PlaceCreateOperation;
  }

  @override
  void update(void Function(PlaceCreateOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PlaceCreateOperation build() => _build();

  _$PlaceCreateOperation _build() {
    _$PlaceCreateOperation _$result;
    try {
      _$result = _$v ??
          _$PlaceCreateOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'PlaceCreateOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'PlaceCreateOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'PlaceCreateOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PlaceCreateOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
