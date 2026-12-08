# comelo_api.api.BarcodesApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**lookupBarcode**](BarcodesApi.md#lookupbarcode) | **GET** /barcodes/{code} | Product data for a barcode


# **lookupBarcode**
> BarcodeLookup lookupBarcode(code)

Product data for a barcode

Product data from Open Food Facts, used to propose the fields of a new product. The server normalizes the code to EAN-13 (12 and 8 digit codes are padded with leading zeros) and answers from its shared cache; on a miss it asks Open Food Facts and caches the answer, \"not found\" included (`found: false`, retried after 1 day). The device never contacts Open Food Facts directly.  Codes that are not 8, 12 or 13 digits are 422 `invalid_barcode`. In-store and restricted-circulation codes (EAN-13 prefixes `02`, `04`, `20`-`29`, such as variable-weight labels from the deli counter) do not identify a product: they are never looked up and are 422 `restricted_barcode`; the product is then created without a barcode. EAN-8 codes are never restricted: store-brand products carry them, so they are normalized to 13 digits and looked up like any other. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getBarcodesApi();
final String code = 8076809513753; // String | Barcode as scanned. Digits only, 8, 12 or 13 long; normalized to EAN-13.

try {
    final response = api.lookupBarcode(code);
    print(response);
} on DioException catch (e) {
    print('Exception when calling BarcodesApi->lookupBarcode: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **code** | **String**| Barcode as scanned. Digits only, 8, 12 or 13 long; normalized to EAN-13. | 

### Return type

[**BarcodeLookup**](BarcodeLookup.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

