# comelo_api.model.Snapshot

## Load the model package
```dart
import 'package:comelo_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**cursor** | **int** | Position in the household's change sequence. Every change to a place, product, product alias or item takes the next value; a device stores the last cursor it received.  | 
**places** | [**BuiltList&lt;Place&gt;**](Place.md) |  | 
**products** | [**BuiltList&lt;Product&gt;**](Product.md) |  | 
**items** | [**BuiltList&lt;Item&gt;**](Item.md) |  | 
**productAliases** | [**BuiltList&lt;ProductAlias&gt;**](ProductAlias.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


