// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_move_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemMoveOperationTypeEnum _$itemMoveOperationTypeEnum_itemPeriodMove =
    const ItemMoveOperationTypeEnum._('itemPeriodMove');
const ItemMoveOperationTypeEnum
    _$itemMoveOperationTypeEnum_unknownDefaultOpenApi =
    const ItemMoveOperationTypeEnum._('unknownDefaultOpenApi');

ItemMoveOperationTypeEnum _$itemMoveOperationTypeEnumValueOf(String name) {
  switch (name) {
    case 'itemPeriodMove':
      return _$itemMoveOperationTypeEnum_itemPeriodMove;
    case 'unknownDefaultOpenApi':
      return _$itemMoveOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemMoveOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemMoveOperationTypeEnum> _$itemMoveOperationTypeEnumValues =
    BuiltSet<ItemMoveOperationTypeEnum>(const <ItemMoveOperationTypeEnum>[
  _$itemMoveOperationTypeEnum_itemPeriodMove,
  _$itemMoveOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemMoveOperationTypeEnum> _$itemMoveOperationTypeEnumSerializer =
    _$ItemMoveOperationTypeEnumSerializer();

class _$ItemMoveOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemMoveOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodMove': 'item.move',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.move': 'itemPeriodMove',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemMoveOperationTypeEnum];
  @override
  final String wireName = 'ItemMoveOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemMoveOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemMoveOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemMoveOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemMoveOperation extends ItemMoveOperation {
  @override
  final String id;
  @override
  final ItemMoveOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemMoveData data;

  factory _$ItemMoveOperation(
          [void Function(ItemMoveOperationBuilder)? updates]) =>
      (ItemMoveOperationBuilder()..update(updates))._build();

  _$ItemMoveOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemMoveOperation rebuild(void Function(ItemMoveOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemMoveOperationBuilder toBuilder() =>
      ItemMoveOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemMoveOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemMoveOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemMoveOperationBuilder
    implements Builder<ItemMoveOperation, ItemMoveOperationBuilder> {
  _$ItemMoveOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemMoveOperationTypeEnum? _type;
  ItemMoveOperationTypeEnum? get type => _$this._type;
  set type(ItemMoveOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemMoveDataBuilder? _data;
  ItemMoveDataBuilder get data => _$this._data ??= ItemMoveDataBuilder();
  set data(ItemMoveDataBuilder? data) => _$this._data = data;

  ItemMoveOperationBuilder() {
    ItemMoveOperation._defaults(this);
  }

  ItemMoveOperationBuilder get _$this {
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
  void replace(ItemMoveOperation other) {
    _$v = other as _$ItemMoveOperation;
  }

  @override
  void update(void Function(ItemMoveOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemMoveOperation build() => _build();

  _$ItemMoveOperation _build() {
    _$ItemMoveOperation _$result;
    try {
      _$result = _$v ??
          _$ItemMoveOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemMoveOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemMoveOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemMoveOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemMoveOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
