// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_discard_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemDiscardOperationTypeEnum
    _$itemDiscardOperationTypeEnum_itemPeriodDiscard =
    const ItemDiscardOperationTypeEnum._('itemPeriodDiscard');
const ItemDiscardOperationTypeEnum
    _$itemDiscardOperationTypeEnum_unknownDefaultOpenApi =
    const ItemDiscardOperationTypeEnum._('unknownDefaultOpenApi');

ItemDiscardOperationTypeEnum _$itemDiscardOperationTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'itemPeriodDiscard':
      return _$itemDiscardOperationTypeEnum_itemPeriodDiscard;
    case 'unknownDefaultOpenApi':
      return _$itemDiscardOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemDiscardOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemDiscardOperationTypeEnum>
    _$itemDiscardOperationTypeEnumValues =
    BuiltSet<ItemDiscardOperationTypeEnum>(const <ItemDiscardOperationTypeEnum>[
  _$itemDiscardOperationTypeEnum_itemPeriodDiscard,
  _$itemDiscardOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemDiscardOperationTypeEnum>
    _$itemDiscardOperationTypeEnumSerializer =
    _$ItemDiscardOperationTypeEnumSerializer();

class _$ItemDiscardOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemDiscardOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodDiscard': 'item.discard',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.discard': 'itemPeriodDiscard',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemDiscardOperationTypeEnum];
  @override
  final String wireName = 'ItemDiscardOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemDiscardOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemDiscardOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemDiscardOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemDiscardOperation extends ItemDiscardOperation {
  @override
  final String id;
  @override
  final ItemDiscardOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemCountData data;

  factory _$ItemDiscardOperation(
          [void Function(ItemDiscardOperationBuilder)? updates]) =>
      (ItemDiscardOperationBuilder()..update(updates))._build();

  _$ItemDiscardOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemDiscardOperation rebuild(
          void Function(ItemDiscardOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemDiscardOperationBuilder toBuilder() =>
      ItemDiscardOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemDiscardOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemDiscardOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemDiscardOperationBuilder
    implements Builder<ItemDiscardOperation, ItemDiscardOperationBuilder> {
  _$ItemDiscardOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemDiscardOperationTypeEnum? _type;
  ItemDiscardOperationTypeEnum? get type => _$this._type;
  set type(ItemDiscardOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemCountDataBuilder? _data;
  ItemCountDataBuilder get data => _$this._data ??= ItemCountDataBuilder();
  set data(ItemCountDataBuilder? data) => _$this._data = data;

  ItemDiscardOperationBuilder() {
    ItemDiscardOperation._defaults(this);
  }

  ItemDiscardOperationBuilder get _$this {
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
  void replace(ItemDiscardOperation other) {
    _$v = other as _$ItemDiscardOperation;
  }

  @override
  void update(void Function(ItemDiscardOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemDiscardOperation build() => _build();

  _$ItemDiscardOperation _build() {
    _$ItemDiscardOperation _$result;
    try {
      _$result = _$v ??
          _$ItemDiscardOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemDiscardOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemDiscardOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemDiscardOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemDiscardOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
