# comelo_api.api.AccountApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**deleteMe**](AccountApi.md#deleteme) | **DELETE** /me | Delete the account
[**getMe**](AccountApi.md#getme) | **GET** /me | Current person
[**updateMe**](AccountApi.md#updateme) | **PATCH** /me | Update name or email


# **deleteMe**
> deleteMe(deleteAccountRequest)

Delete the account

Requires the current password. Memberships are removed; for each household the person owns, the owner role passes to the member with the oldest `joined_at` (ties: lowest `user_id`), and a household left without members is deleted. Past movements stay, attributed to a former member. All tokens are revoked. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getAccountApi();
final DeleteAccountRequest deleteAccountRequest = {"password":"correct horse battery"}; // DeleteAccountRequest | 

try {
    api.deleteMe(deleteAccountRequest);
} on DioException catch (e) {
    print('Exception when calling AccountApi->deleteMe: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **deleteAccountRequest** | [**DeleteAccountRequest**](DeleteAccountRequest.md)|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getMe**
> User getMe()

Current person

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getAccountApi();

try {
    final response = api.getMe();
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->getMe: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**User**](User.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateMe**
> User updateMe(userUpdate)

Update name or email

Only the fields present are changed. Changing `email` requires `current_password`; if it is missing or wrong the call fails with 422 (`errors.current_password`) and nothing is changed. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getAccountApi();
final UserUpdate userUpdate = {"name":"Giulia R."}; // UserUpdate | 

try {
    final response = api.updateMe(userUpdate);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AccountApi->updateMe: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **userUpdate** | [**UserUpdate**](UserUpdate.md)|  | 

### Return type

[**User**](User.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

