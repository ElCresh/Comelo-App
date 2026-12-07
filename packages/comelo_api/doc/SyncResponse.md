# comelo_api.model.SyncResponse

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**results** | [**BuiltList&lt;OperationResult&gt;**](OperationResult.md) | One result per operation of the request, in the same order. | 
**changes** | [**SyncChanges**](SyncChanges.md) |  | 
**cursor** | **int** | Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received.  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


