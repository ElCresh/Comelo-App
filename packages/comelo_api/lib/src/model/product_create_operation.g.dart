// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_create_operation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ProductCreateOperationTypeEnum
    _$productCreateOperationTypeEnum_productPeriodCreate =
    const ProductCreateOperationTypeEnum._('productPeriodCreate');
const ProductCreateOperationTypeEnum
    _$productCreateOperationTypeEnum_unknownDefaultOpenApi =
    const ProductCreateOperationTypeEnum._('unknownDefaultOpenApi');

ProductCreateOperationTypeEnum _$productCreateOperationTypeEnumValueOf(
    String name) {
  switch (name) {
    case 'productPeriodCreate':
      return _$productCreateOperationTypeEnum_productPeriodCreate;
    case 'unknownDefaultOpenApi':
      return _$productCreateOperationTypeEnum_unknownDefaultOpenApi;
    default:
      return _$productCreateOperationTypeEnum_unknownDefaultOpenApi;
  }
}

final BuiltSet<ProductCreateOperationTypeEnum>
    _$productCreateOperationTypeEnumValues = BuiltSet<
        ProductCreateOperationTypeEnum>(const <ProductCreateOperationTypeEnum>[
  _$productCreateOperationTypeEnum_productPeriodCreate,
  _$productCreateOperationTypeEnum_unknownDefaultOpenApi,
]);

Serializer<ProductCreateOperationTypeEnum>
    _$productCreateOperationTypeEnumSerializer =
    _$ProductCreateOperationTypeEnumSerializer();

class _$ProductCreateOperationTypeEnumSerializer
    implements PrimitiveSerializer<ProductCreateOperationTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'productPeriodCreate': 'product.create',
    'unknownDefaultOpenApi': 'unknown_default_open_api',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'product.create': 'productPeriodCreate',
    'unknown_default_open_api': 'unknownDefaultOpenApi',
  };

  @override
  final Iterable<Type> types = const <Type>[ProductCreateOperationTypeEnum];
  @override
  final String wireName = 'ProductCreateOperationTypeEnum';

  @override
  Object serialize(
          Serializers serializers, ProductCreateOperationTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ProductCreateOperationTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ProductCreateOperationTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ProductCreateOperation extends ProductCreateOperation {
  @override
  final String id;
  @override
  final ProductCreateOperationTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final ProductCreateData data;

  factory _$ProductCreateOperation(
          [void Function(ProductCreateOperationBuilder)? updates]) =>
      (ProductCreateOperationBuilder()..update(updates))._build();

  _$ProductCreateOperation._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      required this.data})
      : super._();
  @override
  ProductCreateOperation rebuild(
          void Function(ProductCreateOperationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductCreateOperationBuilder toBuilder() =>
      ProductCreateOperationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductCreateOperation &&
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
    return (newBuiltValueToStringHelper(r'ProductCreateOperation')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('data', data))
        .toString();
  }
}

class ProductCreateOperationBuilder
    implements Builder<ProductCreateOperation, ProductCreateOperationBuilder> {
  _$ProductCreateOperation? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  ProductCreateOperationTypeEnum? _type;
  ProductCreateOperationTypeEnum? get type => _$this._type;
  set type(ProductCreateOperationTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ProductCreateDataBuilder? _data;
  ProductCreateDataBuilder get data =>
      _$this._data ??= ProductCreateDataBuilder();
  set data(ProductCreateDataBuilder? data) => _$this._data = data;

  ProductCreateOperationBuilder() {
    ProductCreateOperation._defaults(this);
  }

  ProductCreateOperationBuilder get _$this {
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
  void replace(ProductCreateOperation other) {
    _$v = other as _$ProductCreateOperation;
  }

  @override
  void update(void Function(ProductCreateOperationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductCreateOperation build() => _build();

  _$ProductCreateOperation _build() {
    _$ProductCreateOperation _$result;
    try {
      _$result = _$v ??
          _$ProductCreateOperation._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'ProductCreateOperation', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'ProductCreateOperation', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'ProductCreateOperation', 'occurredAt'),
            data: data.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'data';
        data.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProductCreateOperation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
