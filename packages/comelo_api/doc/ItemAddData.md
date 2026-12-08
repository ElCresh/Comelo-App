# comelo_api.model.ItemAddData

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**itemId** | **String** |  | 
**productId** | **String** |  | 
**placeId** | **String** |  | 
**count** | **int** |  | 
**expiryDate** | [**Date**](Date.md) |  | [optional] 
**expiryMonthOnly** | **bool** |  | [optional] [default to false]
**countsPieces** | **bool** | Used only when the item is created: `count` is then a number of pieces, not of packages. Ignored for an existing item, which keeps its own value.  | [optional] [default to false]

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


