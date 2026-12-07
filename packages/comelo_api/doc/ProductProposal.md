# comelo_api.model.ProductProposal

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**barcode** | **String** | Product barcode normalized to EAN-13; never an in-store code. | 
**name** | **String** | Name in the language of the account, otherwise Open Food Facts `product_name`. | 
**brand** | **String** | Open Food Facts brands, comma separated. | 
**quantity** | **String** | Open Food Facts `quantity`, proposed as `package_description`. | 
**shape** | [**Shape**](Shape.md) | Shape derived from Open Food Facts as for `BarcodeLookup.shape`; null if nothing matches (clients then show `generic`).  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


