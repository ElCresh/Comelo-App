# comelo_api.model.SyncRequest

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cursor** | **int** | Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received.  | 
**operations** | [**BuiltList&lt;OperationEnvelope&gt;**](OperationEnvelope.md) | Queued operations in the order they were made; may be empty. Each one is sent as an `Operation`; the request only checks its envelope (`OperationEnvelope`).  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


