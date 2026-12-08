# comelo_api.model.ProductUpdateData

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**productId** | **String** |  | 
**barcode** | **String** | As scanned; normalized by the server. | [optional] 
**name** | **String** |  | [optional] 
**brand** | **String** |  | [optional] 
**packageDescription** | **String** |  | [optional] 
**shape** | [**Shape**](Shape.md) |  | [optional] 
**typicalShelfLifeDays** | **int** |  | [optional] 
**openedShelfLifeDays** | **int** |  | [optional] 
**unitsPerPackage** | **int** | Pieces per package; optional, so older clients that omit it leave it unchanged. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


