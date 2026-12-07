# comelo_api.api.InstanceApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getInstance**](InstanceApi.md#getinstance) | **GET** /instance | Instance information


# **getInstance**
> Instance getInstance()

Instance information

Public. Tells a client whether registration is open and where the source code of the running version is published (AGPL-3.0 section 13). 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getInstanceApi();

try {
    final response = api.getInstance();
    print(response);
} on DioException catch (e) {
    print('Exception when calling InstanceApi->getInstance: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Instance**](Instance.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

