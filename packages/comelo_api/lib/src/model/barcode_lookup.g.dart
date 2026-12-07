// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'barcode_lookup.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BarcodeLookup extends BarcodeLookup {
  @override
  final String barcode;
  @override
  final bool found;
  @override
  final String? name;
  @override
  final String? brand;
  @override
  final String? quantity;
  @override
  final Shape? shape;
  @override
  final BuiltList<String> categories;

  factory _$BarcodeLookup([void Function(BarcodeLookupBuilder)? updates]) =>
      (BarcodeLookupBuilder()..update(updates))._build();

  _$BarcodeLookup._(
      {required this.barcode,
      required this.found,
      this.name,
      this.brand,
      this.quantity,
      this.shape,
      required this.categories})
      : super._();
  @override
  BarcodeLookup rebuild(void Function(BarcodeLookupBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BarcodeLookupBuilder toBuilder() => BarcodeLookupBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BarcodeLookup &&
        barcode == other.barcode &&
        found == other.found &&
        name == other.name &&
        brand == other.brand &&
        quantity == other.quantity &&
        shape == other.shape &&
        categories == other.categories;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, barcode.hashCode);
    _$hash = $jc(_$hash, found.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, brand.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, shape.hashCode);
    _$hash = $jc(_$hash, categories.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BarcodeLookup')
          ..add('barcode', barcode)
          ..add('found', found)
          ..add('name', name)
          ..add('brand', brand)
          ..add('quantity', quantity)
          ..add('shape', shape)
          ..add('categories', categories))
        .toString();
  }
}

class BarcodeLookupBuilder
    implements Builder<BarcodeLookup, BarcodeLookupBuilder> {
  _$BarcodeLookup? _$v;

  String? _barcode;
  String? get barcode => _$this._barcode;
  set barcode(String? barcode) => _$this._barcode = barcode;

  bool? _found;
  bool? get found => _$this._found;
  set found(bool? found) => _$this._found = found;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _brand;
  String? get brand => _$this._brand;
  set brand(String? brand) => _$this._brand = brand;

  String? _quantity;
  String? get quantity => _$this._quantity;
  set quantity(String? quantity) => _$this._quantity = quantity;

  Shape? _shape;
  Shape? get shape => _$this._shape;
  set shape(Shape? shape) => _$this._shape = shape;

  ListBuilder<String>? _categories;
  ListBuilder<String> get categories =>
      _$this._categories ??= ListBuilder<String>();
  set categories(ListBuilder<String>? categories) =>
      _$this._categories = categories;

  BarcodeLookupBuilder() {
    BarcodeLookup._defaults(this);
  }

  BarcodeLookupBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _barcode = $v.barcode;
      _found = $v.found;
      _name = $v.name;
      _brand = $v.brand;
      _quantity = $v.quantity;
      _shape = $v.shape;
      _categories = $v.categories.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BarcodeLookup other) {
    _$v = other as _$BarcodeLookup;
  }

  @override
  void update(void Function(BarcodeLookupBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BarcodeLookup build() => _build();

  _$BarcodeLookup _build() {
    _$BarcodeLookup _$result;
    try {
      _$result = _$v ??
          _$BarcodeLookup._(
            barcode: BuiltValueNullFieldError.checkNotNull(
                barcode, r'BarcodeLookup', 'barcode'),
            found: BuiltValueNullFieldError.checkNotNull(
                found, r'BarcodeLookup', 'found'),
            name: name,
            brand: brand,
            quantity: quantity,
            shape: shape,
            categories: categories.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'categories';
        categories.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BarcodeLookup', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
