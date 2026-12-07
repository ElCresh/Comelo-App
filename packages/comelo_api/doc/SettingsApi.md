# comelo_api.api.SettingsApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getSettings**](SettingsApi.md#getsettings) | **GET** /me/settings | Personal settings
[**replaceSettings**](SettingsApi.md#replacesettings) | **PUT** /me/settings | Replace personal settings


# **getSettings**
> Settings getSettings()

Personal settings

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getSettingsApi();

try {
    final response = api.getSettings();
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->getSettings: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**Settings**](Settings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **replaceSettings**
> Settings replaceSettings(settings)

Replace personal settings

All fields are required; the whole object replaces the stored settings.

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getSettingsApi();
final Settings settings = {"locale":"it","timezone":"Europe/Rome","showcase_threshold_days":10,"notifications_enabled":true,"notification_time":"07:30","notification_scope":"threshold","appearance":"system"}; // Settings | 

try {
    final response = api.replaceSettings(settings);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SettingsApi->replaceSettings: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **settings** | [**Settings**](Settings.md)|  | 

### Return type

[**Settings**](Settings.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

