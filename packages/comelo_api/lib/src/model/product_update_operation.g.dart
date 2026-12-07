// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_update_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProductUpdateOperationTypeEnum
    _$productUpdateOperationTypeEnum_productPeriodUpdate =
    const ProductUpdateOperationTypeEnum._('productPeriodUpdate');
const ProductUpdateOperationTypeEnum
    _$productUpdateOperationTypeEnum_unknownDefaultOpenApi =
    const ProductUpdateOperationTypeEnum._('unknownDefaultOpenApi');

ProductUpdateOperationTypeEnum _$productUpdateOperationTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'productPeriodUpdate':
      return _$productUpdateOperationTypeEnum_productPeriodUpdate;
    case 'unknownDefaultOpenApi':
      return _$productUpdateOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$productUpdateOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ProductUpdateOperationTypeEnum>
    _$productUpdateOperationTypeEnumValues = BuiltSet<
        ProductUpdateOperationTypeEnum>(const <ProductUpdateOperationTypeEnum>[
  _$productUpdateOperationTypeEnum_productPeriodUpdate,
  _$productUpdateOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ProductUpdateOperationTypeEnum>
    _$productUpdateOperationTypeEnumSerializer =
    _$ProductUpdateOperationTypeEnumSerializer();

class _$ProductUpdateOperationTypeEnumSerializer
    implements PrimitiveSerializer<ProductUpdateOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'productPeriodUpdate': 'product.update',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'product.update': 'productPeriodUpdate',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ProductUpdateOperationTypeEnum];
  @override
  final String wireName = 'ProductUpdateOperationTypeEnum';

  @override
  Object serialize(
          Serializers serializers, ProductUpdateOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProductUpdateOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProductUpdateOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProductUpdateOperation extends ProductUpdateOperation {
  @override
  final String id;
  @override
  final ProductUpdateOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ProductUpdateData data;

  factory _$ProductUpdateOperation(
          [void Function(ProductUpdateOperationBuilder)? updates]) =>
      (ProductUpdateOperationBuilder()..update(updates))._build();

  _$ProductUpdateOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ProductUpdateOperation rebuild(
          void Function(ProductUpdateOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductUpdateOperationBuilder toBuilder() =>
      ProductUpdateOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductUpdateOperation &&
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
    return (newBuiltValueToStringHelper(r'ProductUpdateOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ProductUpdateOperationBuilder
    implements Builder<ProductUpdateOperation, ProductUpdateOperationBuilder> {
  _$ProductUpdateOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ProductUpdateOperationTypeEnum? _type;
  ProductUpdateOperationTypeEnum? get type => _$this._type;
  set type(ProductUpdateOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ProductUpdateDataBuilder? _data;
  ProductUpdateDataBuilder get data =>
      _$this._data ??= ProductUpdateDataBuilder();
  set data(ProductUpdateDataBuilder? data) => _$this._data = data;

  ProductUpdateOperationBuilder() {
    ProductUpdateOperation._defaults(this);
  }

  ProductUpdateOperationBuilder get _$this {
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
  void replace(ProductUpdateOperation other) {
    _$v = other as _$ProductUpdateOperation;
  }

  @override
  void update(void Function(ProductUpdateOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductUpdateOperation build() => _build();

  _$ProductUpdateOperation _build() {
    _$ProductUpdateOperation _$result;
    try {
      _$result = _$v ??
          _$ProductUpdateOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ProductUpdateOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ProductUpdateOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ProductUpdateOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProductUpdateOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
