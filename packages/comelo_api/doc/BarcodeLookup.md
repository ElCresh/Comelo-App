# comelo_api.model.BarcodeLookup

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**barcode** | **String** | The code normalized to EAN-13. | 
**found** | **bool** |  | 
**name** | **String** | Open Food Facts `product_name`, truncated to 150 characters. | 
**brand** | **String** | Open Food Facts `brands`, truncated to 100 characters. | 
**quantity** | **String** | Open Food Facts `quantity`, proposed as `package_description`; truncated to 50 characters. | 
**shape** | [**Shape**](Shape.md) | Shape derived from Open Food Facts: the first `packagings[].shape` in the `packaging_shapes` map of `data/packaging-shapes.json`, otherwise the first of `categories_tags`, from the most specific, in its `categories` map; null if neither matches (clients then show `generic`).  | 
**categories** | **BuiltList&lt;String&gt;** | Open Food Facts `categories_tags`, from the most general to the most specific. | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


