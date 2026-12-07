# comelo_api.api.ProductsApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**searchProducts**](ProductsApi.md#searchproducts) | **GET** /products/search | Search Open Food Facts products by name


# **searchProducts**
> ProductSearch searchProducts(q)

Search Open Food Facts products by name

Products of Open Food Facts whose name matches `q`, used to propose the fields of a new product (data under the ODbL; credit Open Food Facts). The device never contacts Open Food Facts directly.  The server normalizes the text (lower case, characters of the search query syntax removed, spaces collapsed) and searches in the language of the account (`locale`; the server default when it is not set), with English as a fallback. Results without a product barcode (missing, invalid or in-store codes) or without a name are excluded; at most 10 are returned. Answers are cached by normalized text and language for 7 days, so the same search does not ask Open Food Facts again.  Searches that are not in the cache count towards a limit of the whole instance (`COMELO_OFF_SEARCHES_PER_MINUTE`, 8 by default, under the limit Open Food Facts sets for searches); when it is reached, or Open Food Facts does not answer, the answer is 503 `search_unavailable`. Each person can search at most 10 times a minute (429). 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getProductsApi();
final String q = yogurt; // String | Text to search, 3 to 100 characters after trimming.

try {
    final response = api.searchProducts(q);
    print(response);
} on DioException catch (e) {
    print('Exception when calling ProductsApi->searchProducts: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **q** | **String**| Text to search, 3 to 100 characters after trimming. | 

### Return type

[**ProductSearch**](ProductSearch.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

