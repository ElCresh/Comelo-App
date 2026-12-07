# comelo_api.api.AuthApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createToken**](AuthApi.md#createtoken) | **POST** /auth/token | Sign in
[**register**](AuthApi.md#register) | **POST** /auth/register | Create an account
[**revokeToken**](AuthApi.md#revoketoken) | **DELETE** /auth/token | Sign out


# **createToken**
> TokenResponse createToken(tokenRequest)

Sign in

Exchanges email and password for a token bound to a device. If the account has two-factor authentication and `two_factor_code` is missing, the call fails with 422 and error code `two_factor_required`; the client asks for the code and repeats the call. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getAuthApi();
final TokenRequest tokenRequest = {"email":"giulia@example.com","password":"correct horse battery","device_name":"Pixel 8"}; // TokenRequest | 

try {
    final response = api.createToken(tokenRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->createToken: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **tokenRequest** | [**TokenRequest**](TokenRequest.md)|  | 

### Return type

[**TokenResponse**](TokenResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **register**
> TokenResponse register(registerRequest)

Create an account

Always creates the person's own household (\"My home\", named in the person's language) with the places fridge, freezer and pantry, and returns a token for the device. The language is taken from `Accept-Language` (`it` or `en`, default `en`). If `invitation_token` is valid, the person also joins the invited household and the invitation is consumed. An invalid or expired token while registration is open fails with 422 and `errors.invitation_token`. When registration is closed, a missing, invalid or expired token fails with 403 `registration_closed`. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getAuthApi();
final RegisterRequest registerRequest = {"name":"Giulia","email":"giulia@example.com","password":"correct horse battery","device_name":"Pixel 8"}; // RegisterRequest | 

try {
    final response = api.register(registerRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling AuthApi->register: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **registerRequest** | [**RegisterRequest**](RegisterRequest.md)|  | 

### Return type

[**TokenResponse**](TokenResponse.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeToken**
> revokeToken()

Sign out

Revokes the token used for this request.

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getAuthApi();

try {
    api.revokeToken();
} on DioException catch (e) {
    print('Exception when calling AuthApi->revokeToken: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

