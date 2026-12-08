// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_split_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ItemSplitOperationTypeEnum _$itemSplitOperationTypeEnum_itemPeriodSplit =
    const ItemSplitOperationTypeEnum._('itemPeriodSplit');
const ItemSplitOperationTypeEnum
    _$itemSplitOperationTypeEnum_unknownDefaultOpenApi =
    const ItemSplitOperationTypeEnum._('unknownDefaultOpenApi');

ItemSplitOperationTypeEnum _$itemSplitOperationTypeEnumValueOf(String name) {
  switch (name) {
    case 'itemPeriodSplit':
      return _$itemSplitOperationTypeEnum_itemPeriodSplit;
    case 'unknownDefaultOpenApi':
      return _$itemSplitOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$itemSplitOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ItemSplitOperationTypeEnum> _$itemSplitOperationTypeEnumValues =
    BuiltSet<ItemSplitOperationTypeEnum>(const <ItemSplitOperationTypeEnum>[
  _$itemSplitOperationTypeEnum_itemPeriodSplit,
  _$itemSplitOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ItemSplitOperationTypeEnum> _$itemSplitOperationTypeEnumSerializer =
    _$ItemSplitOperationTypeEnumSerializer();

class _$ItemSplitOperationTypeEnumSerializer
    implements PrimitiveSerializer<ItemSplitOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'itemPeriodSplit': 'item.split',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'item.split': 'itemPeriodSplit',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ItemSplitOperationTypeEnum];
  @override
  final String wireName = 'ItemSplitOperationTypeEnum';

  @override
  Object serialize(Serializers serializers, ItemSplitOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ItemSplitOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ItemSplitOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ItemSplitOperation extends ItemSplitOperation {
  @override
  final String id;
  @override
  final ItemSplitOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ItemSplitData data;

  factory _$ItemSplitOperation(
          [void Function(ItemSplitOperationBuilder)? updates]) =>
      (ItemSplitOperationBuilder()..update(updates))._build();

  _$ItemSplitOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ItemSplitOperation rebuild(
          void Function(ItemSplitOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItemSplitOperationBuilder toBuilder() =>
      ItemSplitOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ItemSplitOperation &&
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
    return (newBuiltValueToStringHelper(r'ItemSplitOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ItemSplitOperationBuilder
    implements Builder<ItemSplitOperation, ItemSplitOperationBuilder> {
  _$ItemSplitOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ItemSplitOperationTypeEnum? _type;
  ItemSplitOperationTypeEnum? get type => _$this._type;
  set type(ItemSplitOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ItemSplitDataBuilder? _data;
  ItemSplitDataBuilder get data => _$this._data ??= ItemSplitDataBuilder();
  set data(ItemSplitDataBuilder? data) => _$this._data = data;

  ItemSplitOperationBuilder() {
    ItemSplitOperation._defaults(this);
  }

  ItemSplitOperationBuilder get _$this {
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
  void replace(ItemSplitOperation other) {
    _$v = other as _$ItemSplitOperation;
  }

  @override
  void update(void Function(ItemSplitOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ItemSplitOperation build() => _build();

  _$ItemSplitOperation _build() {
    _$ItemSplitOperation _$result;
    try {
      _$result = _$v ??
          _$ItemSplitOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ItemSplitOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ItemSplitOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ItemSplitOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ItemSplitOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
