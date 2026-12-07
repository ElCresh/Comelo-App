# comelo_api.api.HouseholdsApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**createHousehold**](HouseholdsApi.md#createhousehold) | **POST** /households | Create a household
[**deleteHousehold**](HouseholdsApi.md#deletehousehold) | **DELETE** /households/{householdId} | Delete a household
[**getHousehold**](HouseholdsApi.md#gethousehold) | **GET** /households/{householdId} | A household
[**listHouseholds**](HouseholdsApi.md#listhouseholds) | **GET** /households | Households of the signed-in person
[**listMembers**](HouseholdsApi.md#listmembers) | **GET** /households/{householdId}/members | Members of a household
[**removeMember**](HouseholdsApi.md#removemember) | **DELETE** /households/{householdId}/members/{userId} | Remove a member or leave
[**transferOwnership**](HouseholdsApi.md#transferownership) | **POST** /households/{householdId}/owner | Hand the owner role to another member
[**updateHousehold**](HouseholdsApi.md#updatehousehold) | **PATCH** /households/{householdId} | Rename a household
[**updateMembership**](HouseholdsApi.md#updatemembership) | **PATCH** /households/{householdId}/membership | Mute or unmute notifications for a household


# **createHousehold**
> HouseholdSummary createHousehold(householdCreate)

Create a household

The creator becomes the owner. The household starts with the places fridge, freezer and pantry. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final HouseholdCreate householdCreate = {"name":"Holiday house"}; // HouseholdCreate | 

try {
    final response = api.createHousehold(householdCreate);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->createHousehold: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdCreate** | [**HouseholdCreate**](HouseholdCreate.md)|  | 

### Return type

[**HouseholdSummary**](HouseholdSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **deleteHousehold**
> deleteHousehold(householdId)

Delete a household

Owner only. The household is deleted for all members: invitations stop being valid and every later call on it receives 404. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.

try {
    api.deleteHousehold(householdId);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->deleteHousehold: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **getHousehold**
> HouseholdSummary getHousehold(householdId)

A household

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.

try {
    final response = api.getHousehold(householdId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->getHousehold: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 

### Return type

[**HouseholdSummary**](HouseholdSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listHouseholds**
> BuiltList<HouseholdSummary> listHouseholds()

Households of the signed-in person

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();

try {
    final response = api.listHouseholds();
    print(response);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->listHouseholds: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**BuiltList&lt;HouseholdSummary&gt;**](HouseholdSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listMembers**
> BuiltList<Member> listMembers(householdId)

Members of a household

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.

try {
    final response = api.listMembers(householdId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->listMembers: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 

### Return type

[**BuiltList&lt;Member&gt;**](Member.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **removeMember**
> removeMember(householdId, userId)

Remove a member or leave

The owner can remove any other member; any member can remove themselves (leave). Removing someone else as a non-owner is 403. When the owner leaves, the owner role passes to the member with the oldest `joined_at` (ties: lowest `user_id`). The last member cannot leave (409 `last_member`): they delete the household instead. After leaving, the person receives 404 on that household. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.
final int userId = 56; // int | Id of the member to remove.

try {
    api.removeMember(householdId, userId);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->removeMember: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 
 **userId** | **int**| Id of the member to remove. | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **transferOwnership**
> HouseholdSummary transferOwnership(householdId, ownerTransfer)

Hand the owner role to another member

Owner only. The previous owner becomes a regular member.

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.
final OwnerTransfer ownerTransfer = {"user_id":15}; // OwnerTransfer | 

try {
    final response = api.transferOwnership(householdId, ownerTransfer);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->transferOwnership: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 
 **ownerTransfer** | [**OwnerTransfer**](OwnerTransfer.md)|  | 

### Return type

[**HouseholdSummary**](HouseholdSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateHousehold**
> HouseholdSummary updateHousehold(householdId, householdUpdate)

Rename a household

Owner only.

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.
final HouseholdUpdate householdUpdate = {"name":"Our flat"}; // HouseholdUpdate | 

try {
    final response = api.updateHousehold(householdId, householdUpdate);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->updateHousehold: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 
 **householdUpdate** | [**HouseholdUpdate**](HouseholdUpdate.md)|  | 

### Return type

[**HouseholdSummary**](HouseholdSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **updateMembership**
> HouseholdSummary updateMembership(householdId, membershipUpdate)

Mute or unmute notifications for a household

Changes only the signed-in person's own membership.

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getHouseholdsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.
final MembershipUpdate membershipUpdate = {"notifications_muted":true}; // MembershipUpdate | 

try {
    final response = api.updateMembership(householdId, membershipUpdate);
    print(response);
} on DioException catch (e) {
    print('Exception when calling HouseholdsApi->updateMembership: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 
 **membershipUpdate** | [**MembershipUpdate**](MembershipUpdate.md)|  | 

### Return type

[**HouseholdSummary**](HouseholdSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

