// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_remove_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemRemoveOperationTypeEnum
    _$itemRemoveOperationTypeEnum_itemPeriodRemove =
    const ItemRemoveOperationTypeEnum._('itemPeriodRemove');
const ItemRemoveOperationTypeEnum
    _$itemRemoveOperationTypeEnum_unknownDefaultOpenApi =
    const ItemRemoveOperationTypeEnum._('unknownDefaultOpenApi');

ItemRemoveOperationTypeEnum _$itemRemoveOperationTypeEnumValueOf(String name) {
  switch (name) {
    case 'itemPeriodRemove':
      return _$itemRemoveOperationTypeEnum_itemPeriodRemove;
    case 'unknownDefaultOpenApi':
      return _$itemRemoveOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemRemoveOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemRemoveOperationTypeEnum>
    _$itemRemoveOperationTypeEnumValues =
    BuiltSet<ItemRemoveOperationTypeEnum>(const <ItemRemoveOperationTypeEnum>[
  _$itemRemoveOperationTypeEnum_itemPeriodRemove,
  _$itemRemoveOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemRemoveOperationTypeEnum>
    _$itemRemoveOperationTypeEnumSerializer =
    _$ItemRemoveOperationTypeEnumSerializer();

class _$ItemRemoveOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemRemoveOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodRemove': 'item.remove',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.remove': 'itemPeriodRemove',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemRemoveOperationTypeEnum];
  @override
  final String wireName = 'ItemRemoveOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemRemoveOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemRemoveOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemRemoveOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemRemoveOperation extends ItemRemoveOperation {
  @override
  final String id;
  @override
  final ItemRemoveOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemCountData data;

  factory _$ItemRemoveOperation(
          [void Function(ItemRemoveOperationBuilder)? updates]) =>
      (ItemRemoveOperationBuilder()..update(updates))._build();

  _$ItemRemoveOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemRemoveOperation rebuild(
          void Function(ItemRemoveOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemRemoveOperationBuilder toBuilder() =>
      ItemRemoveOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemRemoveOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemRemoveOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemRemoveOperationBuilder
    implements Builder<ItemRemoveOperation, ItemRemoveOperationBuilder> {
  _$ItemRemoveOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemRemoveOperationTypeEnum? _type;
  ItemRemoveOperationTypeEnum? get type => _$this._type;
  set type(ItemRemoveOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemCountDataBuilder? _data;
  ItemCountDataBuilder get data => _$this._data ??= ItemCountDataBuilder();
  set data(ItemCountDataBuilder? data) => _$this._data = data;

  ItemRemoveOperationBuilder() {
    ItemRemoveOperation._defaults(this);
  }

  ItemRemoveOperationBuilder get _$this {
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
  void replace(ItemRemoveOperation other) {
    _$v = other as _$ItemRemoveOperation;
  }

  @override
  void update(void Function(ItemRemoveOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemRemoveOperation build() => _build();

  _$ItemRemoveOperation _build() {
    _$ItemRemoveOperation _$result;
    try {
      _$result = _$v ??
          _$ItemRemoveOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemRemoveOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemRemoveOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemRemoveOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemRemoveOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
