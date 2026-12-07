// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_add_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemAddOperationTypeEnum _$itemAddOperationTypeEnum_itemPeriodAdd =
    const ItemAddOperationTypeEnum._('itemPeriodAdd');
const ItemAddOperationTypeEnum
    _$itemAddOperationTypeEnum_unknownDefaultOpenApi =
    const ItemAddOperationTypeEnum._('unknownDefaultOpenApi');

ItemAddOperationTypeEnum _$itemAddOperationTypeEnumValueOf(String name) {
  switch (name) {
    case 'itemPeriodAdd':
      return _$itemAddOperationTypeEnum_itemPeriodAdd;
    case 'unknownDefaultOpenApi':
      return _$itemAddOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemAddOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemAddOperationTypeEnum> _$itemAddOperationTypeEnumValues =
    BuiltSet<ItemAddOperationTypeEnum>(const <ItemAddOperationTypeEnum>[
  _$itemAddOperationTypeEnum_itemPeriodAdd,
  _$itemAddOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemAddOperationTypeEnum> _$itemAddOperationTypeEnumSerializer =
    _$ItemAddOperationTypeEnumSerializer();

class _$ItemAddOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemAddOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodAdd': 'item.add',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.add': 'itemPeriodAdd',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemAddOperationTypeEnum];
  @override
  final String wireName = 'ItemAddOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemAddOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemAddOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemAddOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemAddOperation extends ItemAddOperation {
  @override
  final String id;
  @override
  final ItemAddOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemAddData data;

  factory _$ItemAddOperation(
          [void Function(ItemAddOperationBuilder)? updates]) =>
      (ItemAddOperationBuilder()..update(updates))._build();

  _$ItemAddOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemAddOperation rebuild(void Function(ItemAddOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemAddOperationBuilder toBuilder() =>
      ItemAddOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemAddOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemAddOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemAddOperationBuilder
    implements Builder<ItemAddOperation, ItemAddOperationBuilder> {
  _$ItemAddOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemAddOperationTypeEnum? _type;
  ItemAddOperationTypeEnum? get type => _$this._type;
  set type(ItemAddOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemAddDataBuilder? _data;
  ItemAddDataBuilder get data => _$this._data ??= ItemAddDataBuilder();
  set data(ItemAddDataBuilder? data) => _$this._data = data;

  ItemAddOperationBuilder() {
    ItemAddOperation._defaults(this);
  }

  ItemAddOperationBuilder get _$this {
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
  void replace(ItemAddOperation other) {
    _$v = other as _$ItemAddOperation;
  }

  @override
  void update(void Function(ItemAddOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemAddOperation build() => _build();

  _$ItemAddOperation _build() {
    _$ItemAddOperation _$result;
    try {
      _$result = _$v ??
          _$ItemAddOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemAddOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemAddOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemAddOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemAddOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
