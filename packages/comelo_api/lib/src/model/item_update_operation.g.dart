// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_update_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemUpdateOperationTypeEnum
    _$itemUpdateOperationTypeEnum_itemPeriodUpdate =
    const ItemUpdateOperationTypeEnum._('itemPeriodUpdate');
const ItemUpdateOperationTypeEnum
    _$itemUpdateOperationTypeEnum_unknownDefaultOpenApi =
    const ItemUpdateOperationTypeEnum._('unknownDefaultOpenApi');

ItemUpdateOperationTypeEnum _$itemUpdateOperationTypeEnumValueOf(String name) {
  switch (name) {
    case 'itemPeriodUpdate':
      return _$itemUpdateOperationTypeEnum_itemPeriodUpdate;
    case 'unknownDefaultOpenApi':
      return _$itemUpdateOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemUpdateOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemUpdateOperationTypeEnum>
    _$itemUpdateOperationTypeEnumValues =
    BuiltSet<ItemUpdateOperationTypeEnum>(const <ItemUpdateOperationTypeEnum>[
  _$itemUpdateOperationTypeEnum_itemPeriodUpdate,
  _$itemUpdateOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemUpdateOperationTypeEnum>
    _$itemUpdateOperationTypeEnumSerializer =
    _$ItemUpdateOperationTypeEnumSerializer();

class _$ItemUpdateOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemUpdateOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodUpdate': 'item.update',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.update': 'itemPeriodUpdate',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemUpdateOperationTypeEnum];
  @override
  final String wireName = 'ItemUpdateOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemUpdateOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemUpdateOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemUpdateOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemUpdateOperation extends ItemUpdateOperation {
  @override
  final String id;
  @override
  final ItemUpdateOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemUpdateData data;

  factory _$ItemUpdateOperation(
          [void Function(ItemUpdateOperationBuilder)? updates]) =>
      (ItemUpdateOperationBuilder()..update(updates))._build();

  _$ItemUpdateOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemUpdateOperation rebuild(
          void Function(ItemUpdateOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemUpdateOperationBuilder toBuilder() =>
      ItemUpdateOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemUpdateOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemUpdateOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemUpdateOperationBuilder
    implements Builder<ItemUpdateOperation, ItemUpdateOperationBuilder> {
  _$ItemUpdateOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemUpdateOperationTypeEnum? _type;
  ItemUpdateOperationTypeEnum? get type => _$this._type;
  set type(ItemUpdateOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemUpdateDataBuilder? _data;
  ItemUpdateDataBuilder get data => _$this._data ??= ItemUpdateDataBuilder();
  set data(ItemUpdateDataBuilder? data) => _$this._data = data;

  ItemUpdateOperationBuilder() {
    ItemUpdateOperation._defaults(this);
  }

  ItemUpdateOperationBuilder get _$this {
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
  void replace(ItemUpdateOperation other) {
    _$v = other as _$ItemUpdateOperation;
  }

  @override
  void update(void Function(ItemUpdateOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemUpdateOperation build() => _build();

  _$ItemUpdateOperation _build() {
    _$ItemUpdateOperation _$result;
    try {
      _$result = _$v ??
          _$ItemUpdateOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemUpdateOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemUpdateOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemUpdateOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemUpdateOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
