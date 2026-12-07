// The product data of Open Food Facts, through the server: by barcode and
// by name. The generated client and its models are used only here.

import 'package:comelo_api/comelo_api.dart' as gen;
import 'package:dio/dio.dart';

import '../domain/pantry_item.dart';
import 'api_error.dart';

/// What Open Food Facts knows of a barcode (`BarcodeLookup`). Every field
/// but [barcode] and [found] is null when the product is not found.
class BarcodeResult {
  const BarcodeResult({
    required this.barcode,
    required this.found,
    this.name,
    this.brand,
    this.quantity,
    this.shape,
  });

  /// The code as EAN-13.
  final String barcode;
  final bool found;
  final String? name;
  final String? brand;

  /// Proposed as the package description.
  final String? quantity;

  /// Null when Open Food Facts gives no hint: the product is then drawn
  /// as [PackageShape.generic].
  final PackageShape? shape;
}

/// A product of Open Food Facts proposed by a search by name.
class ProductProposal {
  const ProductProposal({
    required this.barcode,
    required this.name,
    this.brand,
    this.quantity,
    this.shape,
  });

  /// The code as EAN-13; never an in-store code.
  final String barcode;
  final String name;
  final String? brand;
  final String? quantity;
  final PackageShape? shape;
}

/// Why Open Food Facts could not answer.
sealed class LookupFailure implements Exception {
  const LookupFailure();
}

/// No connection, Open Food Facts down (503) or too many searches (429):
/// only the catalogue can be shown.
final class LookupUnavailable extends LookupFailure {
  const LookupUnavailable();

  @override
  String toString() => 'LookupUnavailable()';
}

/// An in-store or restricted-circulation code (422 `restricted_barcode`).
final class RestrictedBarcode extends LookupFailure {
  const RestrictedBarcode();

  @override
  String toString() => 'RestrictedBarcode()';
}

/// Not a code of 8, 12 or 13 digits (422 `invalid_barcode`).
final class InvalidBarcode extends LookupFailure {
  const InvalidBarcode();

  @override
  String toString() => 'InvalidBarcode()';
}

/// Every method throws a [LookupFailure] when the call fails.
abstract interface class ProductLookupApi {
  /// `lookupBarcode`.
  Future<BarcodeResult> barcode(String code);

  /// `searchProducts`: at most 10 proposals for [q], of 3 to 100
  /// characters.
  Future<List<ProductProposal>> byName(String q);
}

/// [ProductLookupApi] over the client generated from the contract.
class GeneratedProductLookupApi implements ProductLookupApi {
  GeneratedProductLookupApi(this._api);

  final gen.ComeloApi _api;

  @override
  Future<BarcodeResult> barcode(String code) async {
    final response = await _call(
      () => _api.getBarcodesApi().lookupBarcode(code: code),
    );
    final lookup = response.data;
    if (lookup == null) throw const LookupUnavailable();
    return BarcodeResult(
      barcode: lookup.barcode,
      found: lookup.found,
      name: lookup.name,
      brand: lookup.brand,
      quantity: lookup.quantity,
      shape: _shape(lookup.shape),
    );
  }

  @override
  Future<List<ProductProposal>> byName(String q) async {
    final response = await _call(
      () => _api.getProductsApi().searchProducts(q: q),
    );
    final search = response.data;
    if (search == null) throw const LookupUnavailable();
    return [
      for (final p in search.results)
        ProductProposal(
          barcode: p.barcode,
          name: p.name,
          brand: p.brand,
          quantity: p.quantity,
          shape: _shape(p.shape),
        ),
    ];
  }

  static PackageShape? _shape(gen.Shape? shape) => switch (shape) {
    gen.Shape.jar => PackageShape.jar,
    gen.Shape.bottle => PackageShape.bottle,
    gen.Shape.can => PackageShape.can,
    gen.Shape.box => PackageShape.box,
    gen.Shape.carton => PackageShape.carton,
    gen.Shape.bag => PackageShape.bag,
    gen.Shape.tray => PackageShape.tray,
    gen.Shape.eggCarton => PackageShape.eggCarton,
    gen.Shape.generic => PackageShape.generic,
    _ => null,
  };

  /// Maps the failures of the call: the two 422 of a code to their own
  /// errors, anything else to [LookupUnavailable], since a search that
  /// fails never stops the person from adding a product.
  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      final failure = apiFailureFrom(e);
      throw switch (failure) {
        ValidationFailure(code: 'restricted_barcode') =>
          const RestrictedBarcode(),
        ValidationFailure(code: 'invalid_barcode') => const InvalidBarcode(),
        _ => const LookupUnavailable(),
      };
    }
  }
}
