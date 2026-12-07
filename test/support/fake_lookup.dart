// Open Food Facts as the widget tests want it, without a server.

import 'package:comelo/api/product_lookup_api.dart';

/// Answers from [barcodes] and [proposals], or throws [failure]; records
/// every call.
class FakeLookup implements ProductLookupApi {
  final barcodeCalls = <String>[];
  final nameCalls = <String>[];
  Map<String, BarcodeResult> barcodes = {};
  List<ProductProposal> proposals = [];
  LookupFailure? failure;

  @override
  Future<BarcodeResult> barcode(String code) async {
    barcodeCalls.add(code);
    if (failure case final f?) throw f;
    return barcodes[code] ?? BarcodeResult(barcode: code, found: false);
  }

  @override
  Future<List<ProductProposal>> byName(String q) async {
    nameCalls.add(q);
    if (failure case final f?) throw f;
    return proposals;
  }
}
