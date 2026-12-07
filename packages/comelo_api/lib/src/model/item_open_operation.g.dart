// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_open_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemOpenOperationTypeEnum _$itemOpenOperationTypeEnum_itemPeriodOpen =
    const ItemOpenOperationTypeEnum._('itemPeriodOpen');
const ItemOpenOperationTypeEnum
    _$itemOpenOperationTypeEnum_unknownDefaultOpenApi =
    const ItemOpenOperationTypeEnum._('unknownDefaultOpenApi');

ItemOpenOperationTypeEnum _$itemOpenOperationTypeEnumValueOf(String name) {
  switch (name) {
    case 'itemPeriodOpen':
      return _$itemOpenOperationTypeEnum_itemPeriodOpen;
    case 'unknownDefaultOpenApi':
      return _$itemOpenOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemOpenOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemOpenOperationTypeEnum> _$itemOpenOperationTypeEnumValues =
    BuiltSet<ItemOpenOperationTypeEnum>(const <ItemOpenOperationTypeEnum>[
  _$itemOpenOperationTypeEnum_itemPeriodOpen,
  _$itemOpenOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemOpenOperationTypeEnum> _$itemOpenOperationTypeEnumSerializer =
    _$ItemOpenOperationTypeEnumSerializer();

class _$ItemOpenOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemOpenOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodOpen': 'item.open',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.open': 'itemPeriodOpen',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemOpenOperationTypeEnum];
  @override
  final String wireName = 'ItemOpenOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemOpenOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemOpenOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemOpenOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemOpenOperation extends ItemOpenOperation {
  @override
  final String id;
  @override
  final ItemOpenOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemOpenData data;

  factory _$ItemOpenOperation(
          [void Function(ItemOpenOperationBuilder)? updates]) =>
      (ItemOpenOperationBuilder()..update(updates))._build();

  _$ItemOpenOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemOpenOperation rebuild(void Function(ItemOpenOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemOpenOperationBuilder toBuilder() =>
      ItemOpenOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemOpenOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemOpenOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemOpenOperationBuilder
    implements Builder<ItemOpenOperation, ItemOpenOperationBuilder> {
  _$ItemOpenOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemOpenOperationTypeEnum? _type;
  ItemOpenOperationTypeEnum? get type => _$this._type;
  set type(ItemOpenOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemOpenDataBuilder? _data;
  ItemOpenDataBuilder get data => _$this._data ??= ItemOpenDataBuilder();
  set data(ItemOpenDataBuilder? data) => _$this._data = data;

  ItemOpenOperationBuilder() {
    ItemOpenOperation._defaults(this);
  }

  ItemOpenOperationBuilder get _$this {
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
  void replace(ItemOpenOperation other) {
    _$v = other as _$ItemOpenOperation;
  }

  @override
  void update(void Function(ItemOpenOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemOpenOperation build() => _build();

  _$ItemOpenOperation _build() {
    _$ItemOpenOperation _$result;
    try {
      _$result = _$v ??
          _$ItemOpenOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemOpenOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemOpenOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemOpenOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemOpenOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
