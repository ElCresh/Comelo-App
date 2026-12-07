// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_search.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ProductSearch extends ProductSearch {
  @override
  final BuiltList<ProductProposal> results;

  factory _$ProductSearch([void Function(ProductSearchBuilder)? updates]) =>
      (ProductSearchBuilder()..update(updates))._build();

  _$ProductSearch._({required this.results}) : super._();
  @override
  ProductSearch rebuild(void Function(ProductSearchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ProductSearchBuilder toBuilder() => ProductSearchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ProductSearch && results == other.results;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, results.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ProductSearch')
          ..add('results', results))
        .toString();
  }
}

class ProductSearchBuilder
    implements Builder<ProductSearch, ProductSearchBuilder> {
  _$ProductSearch? _$v;

  ListBuilder<ProductProposal>? _results;
  ListBuilder<ProductProposal> get results =>
      _$this._results ??= ListBuilder<ProductProposal>();
  set results(ListBuilder<ProductProposal>? results) =>
      _$this._results = results;

  ProductSearchBuilder() {
    ProductSearch._defaults(this);
  }

  ProductSearchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _results = $v.results.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ProductSearch other) {
    _$v = other as _$ProductSearch;
  }

  @override
  void update(void Function(ProductSearchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ProductSearch build() => _build();

  _$ProductSearch _build() {
    _$ProductSearch _$result;
    try {
      _$result = _$v ??
          _$ProductSearch._(
            results: results.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'results';
        results.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ProductSearch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
