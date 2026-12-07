// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_consume_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemConsumeOperationTypeEnum
    _$itemConsumeOperationTypeEnum_itemPeriodConsume =
    const ItemConsumeOperationTypeEnum._('itemPeriodConsume');
const ItemConsumeOperationTypeEnum
    _$itemConsumeOperationTypeEnum_unknownDefaultOpenApi =
    const ItemConsumeOperationTypeEnum._('unknownDefaultOpenApi');

ItemConsumeOperationTypeEnum _$itemConsumeOperationTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'itemPeriodConsume':
      return _$itemConsumeOperationTypeEnum_itemPeriodConsume;
    case 'unknownDefaultOpenApi':
      return _$itemConsumeOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemConsumeOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemConsumeOperationTypeEnum>
    _$itemConsumeOperationTypeEnumValues =
    BuiltSet<ItemConsumeOperationTypeEnum>(const <ItemConsumeOperationTypeEnum>[
  _$itemConsumeOperationTypeEnum_itemPeriodConsume,
  _$itemConsumeOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemConsumeOperationTypeEnum>
    _$itemConsumeOperationTypeEnumSerializer =
    _$ItemConsumeOperationTypeEnumSerializer();

class _$ItemConsumeOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemConsumeOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodConsume': 'item.consume',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.consume': 'itemPeriodConsume',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemConsumeOperationTypeEnum];
  @override
  final String wireName = 'ItemConsumeOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemConsumeOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemConsumeOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemConsumeOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemConsumeOperation extends ItemConsumeOperation {
  @override
  final String id;
  @override
  final ItemConsumeOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemCountData data;

  factory _$ItemConsumeOperation(
          [void Function(ItemConsumeOperationBuilder)? updates]) =>
      (ItemConsumeOperationBuilder()..update(updates))._build();

  _$ItemConsumeOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemConsumeOperation rebuild(
          void Function(ItemConsumeOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemConsumeOperationBuilder toBuilder() =>
      ItemConsumeOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemConsumeOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemConsumeOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemConsumeOperationBuilder
    implements Builder<ItemConsumeOperation, ItemConsumeOperationBuilder> {
  _$ItemConsumeOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemConsumeOperationTypeEnum? _type;
  ItemConsumeOperationTypeEnum? get type => _$this._type;
  set type(ItemConsumeOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemCountDataBuilder? _data;
  ItemCountDataBuilder get data => _$this._data ??= ItemCountDataBuilder();
  set data(ItemCountDataBuilder? data) => _$this._data = data;

  ItemConsumeOperationBuilder() {
    ItemConsumeOperation._defaults(this);
  }

  ItemConsumeOperationBuilder get _$this {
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
  void replace(ItemConsumeOperation other) {
    _$v = other as _$ItemConsumeOperation;
  }

  @override
  void update(void Function(ItemConsumeOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemConsumeOperation build() => _build();

  _$ItemConsumeOperation _build() {
    _$ItemConsumeOperation _$result;
    try {
      _$result = _$v ??
          _$ItemConsumeOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemConsumeOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemConsumeOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemConsumeOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemConsumeOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
