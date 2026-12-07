# comelo_api.api.InvitationsApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**acceptInvitation**](InvitationsApi.md#acceptinvitation) | **POST** /invitations/{token}/accept | Accept an invitation
[**createInvitation**](InvitationsApi.md#createinvitation) | **POST** /households/{householdId}/invitations | Create an invitation
[**listInvitations**](InvitationsApi.md#listinvitations) | **GET** /households/{householdId}/invitations | Pending invitations
[**previewInvitation**](InvitationsApi.md#previewinvitation) | **GET** /invitations/{token} | Preview an invitation
[**revokeInvitation**](InvitationsApi.md#revokeinvitation) | **DELETE** /households/{householdId}/invitations/{invitationId} | Revoke an invitation


# **acceptInvitation**
> HouseholdSummary acceptInvitation(token)

Accept an invitation

Adds the signed-in person to the household as a member and consumes the invitation. Fails with 404 if the token is unknown or no longer valid (expired, used, revoked, household deleted) and with 409 `already_member` if the person already belongs to the household. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getInvitationsApi();
final String token = token_example; // String | Secret invitation token, as shown at creation: at least 128 random bits, stored and compared by the server only as a hash. 

try {
    final response = api.acceptInvitation(token);
    print(response);
} on DioException catch (e) {
    print('Exception when calling InvitationsApi->acceptInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**| Secret invitation token, as shown at creation: at least 128 random bits, stored and compared by the server only as a hash.  | 

### Return type

[**HouseholdSummary**](HouseholdSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **createInvitation**
> Invitation createInvitation(householdId)

Create an invitation

Owner only. The invitation is single-use and expires 7 days after creation. The token and the link are returned only in this response. The token carries at least 128 random bits; the server stores only its hash and compares hashes when a token is presented. Invitation pages (the link in `url`) are served with `Referrer-Policy: no-referrer`, so the token never leaks to other sites. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getInvitationsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.

try {
    final response = api.createInvitation(householdId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling InvitationsApi->createInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 

### Return type

[**Invitation**](Invitation.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **listInvitations**
> BuiltList<InvitationSummary> listInvitations(householdId)

Pending invitations

Owner only. Lists valid invitations (not accepted, not revoked, not expired). The secret token is never shown again after creation. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getInvitationsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.

try {
    final response = api.listInvitations(householdId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling InvitationsApi->listInvitations: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 

### Return type

[**BuiltList&lt;InvitationSummary&gt;**](InvitationSummary.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **previewInvitation**
> InvitationPreview previewInvitation(token)

Preview an invitation

Public, so the app or web page can show who invited the person before sign-in. An unknown token returns 404; a known token that is expired, used or revoked returns `valid: false`. Tokens are looked up by hash, and invitation pages are served with `Referrer-Policy: no-referrer`. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getInvitationsApi();
final String token = token_example; // String | Secret invitation token, as shown at creation: at least 128 random bits, stored and compared by the server only as a hash. 

try {
    final response = api.previewInvitation(token);
    print(response);
} on DioException catch (e) {
    print('Exception when calling InvitationsApi->previewInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **token** | **String**| Secret invitation token, as shown at creation: at least 128 random bits, stored and compared by the server only as a hash.  | 

### Return type

[**InvitationPreview**](InvitationPreview.md)

### Authorization

No authorization required

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **revokeInvitation**
> revokeInvitation(householdId, invitationId)

Revoke an invitation

Owner only. A revoked invitation can no longer be accepted.

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getInvitationsApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.
final String invitationId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | 

try {
    api.revokeInvitation(householdId, invitationId);
} on DioException catch (e) {
    print('Exception when calling InvitationsApi->revokeInvitation: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 
 **invitationId** | **String**|  | 

### Return type

void (empty response body)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

