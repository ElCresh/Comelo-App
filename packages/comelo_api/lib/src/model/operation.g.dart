// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const OperationTypeEnum _$operationTypeEnum_placePeriodCreate =
    const OperationTypeEnum._('placePeriodCreate');
const OperationTypeEnum _$operationTypeEnum_placePeriodUpdate =
    const OperationTypeEnum._('placePeriodUpdate');
const OperationTypeEnum _$operationTypeEnum_placePeriodDelete =
    const OperationTypeEnum._('placePeriodDelete');
const OperationTypeEnum _$operationTypeEnum_productPeriodCreate =
    const OperationTypeEnum._('productPeriodCreate');
const OperationTypeEnum _$operationTypeEnum_productPeriodUpdate =
    const OperationTypeEnum._('productPeriodUpdate');
const OperationTypeEnum _$operationTypeEnum_itemPeriodAdd =
    const OperationTypeEnum._('itemPeriodAdd');
const OperationTypeEnum _$operationTypeEnum_itemPeriodConsume =
    const OperationTypeEnum._('itemPeriodConsume');
const OperationTypeEnum _$operationTypeEnum_itemPeriodDiscard =
    const OperationTypeEnum._('itemPeriodDiscard');
const OperationTypeEnum _$operationTypeEnum_itemPeriodRemove =
    const OperationTypeEnum._('itemPeriodRemove');
const OperationTypeEnum _$operationTypeEnum_itemPeriodOpen =
    const OperationTypeEnum._('itemPeriodOpen');
const OperationTypeEnum _$operationTypeEnum_itemPeriodMove =
    const OperationTypeEnum._('itemPeriodMove');
const OperationTypeEnum _$operationTypeEnum_itemPeriodSplit =
    const OperationTypeEnum._('itemPeriodSplit');
const OperationTypeEnum _$operationTypeEnum_itemPeriodUpdate =
    const OperationTypeEnum._('itemPeriodUpdate');
const OperationTypeEnum _$operationTypeEnum_unknownDefaultOpenApi =
    const OperationTypeEnum._('unknownDefaultOpenApi');

OperationTypeEnum _$operationTypeEnumValueOf(String name) {
  switch (name) {
    case 'placePeriodCreate':
      return _$operationTypeEnum_placePeriodCreate;
    case 'placePeriodUpdate':
      return _$operationTypeEnum_placePeriodUpdate;
    case 'placePeriodDelete':
      return _$operationTypeEnum_placePeriodDelete;
    case 'productPeriodCreate':
      return _$operationTypeEnum_productPeriodCreate;
    case 'productPeriodUpdate':
      return _$operationTypeEnum_productPeriodUpdate;
    case 'itemPeriodAdd':
      return _$operationTypeEnum_itemPeriodAdd;
    case 'itemPeriodConsume':
      return _$operationTypeEnum_itemPeriodConsume;
    case 'itemPeriodDiscard':
      return _$operationTypeEnum_itemPeriodDiscard;
    case 'itemPeriodRemove':
      return _$operationTypeEnum_itemPeriodRemove;
    case 'itemPeriodOpen':
      return _$operationTypeEnum_itemPeriodOpen;
    case 'itemPeriodMove':
      return _$operationTypeEnum_itemPeriodMove;
    case 'itemPeriodSplit':
      return _$operationTypeEnum_itemPeriodSplit;
    case 'itemPeriodUpdate':
      return _$operationTypeEnum_itemPeriodUpdate;
    case 'unknownDefaultOpenApi':
      return _$operationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$operationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<OperationTypeEnum> _$operationTypeEnumValues =
    BuiltSet<OperationTypeEnum>(const <OperationTypeEnum>[
  _$operationTypeEnum_placePeriodCreate,
  _$operationTypeEnum_placePeriodUpdate,
  _$operationTypeEnum_placePeriodDelete,
  _$operationTypeEnum_productPeriodCreate,
  _$operationTypeEnum_productPeriodUpdate,
  _$operationTypeEnum_itemPeriodAdd,
  _$operationTypeEnum_itemPeriodConsume,
  _$operationTypeEnum_itemPeriodDiscard,
  _$operationTypeEnum_itemPeriodRemove,
  _$operationTypeEnum_itemPeriodOpen,
  _$operationTypeEnum_itemPeriodMove,
  _$operationTypeEnum_itemPeriodSplit,
  _$operationTypeEnum_itemPeriodUpdate,
  _$operationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<OperationTypeEnum> _$operationTypeEnumSerializer =
    _$OperationTypeEnumSerializer();

class _$OperationTypeEnumSerializer
    implements PrimitiveSerializer<OperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'placePeriodCreate': 'place.create',
    'placePeriodUpdate': 'place.update',
    'placePeriodDelete': 'place.delete',
    'productPeriodCreate': 'product.create',
    'productPeriodUpdate': 'product.update',
    'itemPeriodAdd': 'item.add',
    'itemPeriodConsume': 'item.consume',
    'itemPeriodDiscard': 'item.discard',
    'itemPeriodRemove': 'item.remove',
    'itemPeriodOpen': 'item.open',
    'itemPeriodMove': 'item.move',
    'itemPeriodSplit': 'item.split',
    'itemPeriodUpdate': 'item.update',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'place.create': 'placePeriodCreate',
    'place.update': 'placePeriodUpdate',
    'place.delete': 'placePeriodDelete',
    'product.create': 'productPeriodCreate',
    'product.update': 'productPeriodUpdate',
    'item.add': 'itemPeriodAdd',
    'item.consume': 'itemPeriodConsume',
    'item.discard': 'itemPeriodDiscard',
    'item.remove': 'itemPeriodRemove',
    'item.open': 'itemPeriodOpen',
    'item.move': 'itemPeriodMove',
    'item.split': 'itemPeriodSplit',
    'item.update': 'itemPeriodUpdate',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[OperationTypeEnum];
  @override
  final String wireName = 'OperationTypeEnum';

  @override
  Object serialize(Serializers serializers, OperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  OperationTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      OperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Operation extends Operation {
  @override
  final OneOf oneOf;

  factory _$Operation([void Function(OperationBuilder)? updates]) =>
      (OperationBuilder()..update(updates))._build();

  _$Operation._({required this.oneOf}) : super._();
  @override
  Operation rebuild(void Function(OperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OperationBuilder toBuilder() => OperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Operation && oneOf == other.oneOf;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, oneOf.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Operation')..add('oneOf', oneOf))
        .toString();
  }
}

class OperationBuilder implements Builder<Operation, OperationBuilder> {
  _$Operation? _$v;

  OneOf? _oneOf;
  OneOf? get oneOf => _$this._oneOf;
  set oneOf(OneOf? oneOf) => _$this._oneOf = oneOf;

  OperationBuilder() {
    Operation._defaults(this);
  }

  OperationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _oneOf = $v.oneOf;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Operation other) {
    _$v = other as _$Operation;
  }

  @override
  void update(void Function(OperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Operation build() => _build();

  _$Operation _build() {
    final _$result = _$v ??
        _$Operation._(
          oneOf: BuiltValueNullFieldError.checkNotNull(
              oneOf, r'Operation', 'oneOf'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
