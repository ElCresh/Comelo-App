# comelo_api.api.SyncApi

## Load the API package
```dart
import 'package:comelo_api/api.dart';
```

All URIs are relative to */api/v1*

Method | HTTP request | Description
------------- | ------------- | -------------
[**getSnapshot**](SyncApi.md#getsnapshot) | **GET** /households/{householdId}/snapshot | Full state of a household
[**syncHousehold**](SyncApi.md#synchousehold) | **POST** /households/{householdId}/sync | Send queued operations and receive changes


# **getSnapshot**
> Snapshot getSnapshot(householdId)

Full state of a household

Returns the current state of the household and the cursor to use for the next sync. A device calls it on first use of a household and after a 422 `invalid_cursor`. The rows and the cursor are read in one transaction under the same household lock as sync, so the cursor matches the rows exactly and no change is missed or seen twice.  Contents: places that are not deleted, all products, all product aliases and **only the items that are not closed** (`closed: false`). Closed items stay on the server for statistics but are never part of a snapshot; devices learn about items that become closed through `POST /households/{householdId}/sync`. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getSyncApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.

try {
    final response = api.getSnapshot(householdId);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SyncApi->getSnapshot: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 

### Return type

[**Snapshot**](Snapshot.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **syncHousehold**
> SyncResponse syncHousehold(householdId, syncRequest)

Send queued operations and receive changes

The device sends the operations queued since the last sync (at most 500, in the order they were made) and the cursor it last received; the server applies them and returns one result per operation, in the same order, plus every change after that cursor. A request with no operations only pulls changes.  Processing: 1. Not a member, or household deleted: 404. 2. Only the envelope is validated for the whole request: `cursor`, at most 500    `operations`, and for each operation a uuid `id`, a string `type` and an    `occurred_at`. If the envelope is not valid, 422 and no operation is applied. A    `cursor` greater than the household's last assigned value is 422 with    `error: invalid_cursor`; the device then reloads the snapshot. The `type` and    `data` of each operation are checked one by one in step 4, so one bad operation    never blocks the queue. 3. Syncs of the same household are applied one at a time. Operations are applied in    array order; a `rejected` result does not stop the following ones. 4. For each operation: an `id` already received for this household gives `duplicate`    with no effect, so a batch sent twice (for example after a network timeout) never    applies twice; an `id` already used in another household gives `rejected`    `id_conflict`. An unknown `type` gives `rejected` `unsupported_operation`, and    `data` that does not match the schema of its type (`PlaceCreateOperation` ...    `ItemUpdateOperation`) gives `rejected` `invalid_data`; both are recorded like    other rejections. Every `product_id` in `data` that is the `old_product_id` of a    product alias is replaced by the alias's `product_id`. Then the rule of the type    applies (below). `occurred_at` is informative only and never decides the order. 5. `changes` holds the current state of every row changed after the request's    `cursor`, including the effects of this request: places that are not deleted,    products, items (closed ones too, with `closed: true`, so devices can drop them),    product aliases, and the ids of deleted places in `deleted.places`. 6. `cursor` is the household's last assigned value after the request.  Identical items: items of the same product (after aliases), place, `expiry_date`, `expiry_month_only` and `counts_pieces`, not opened and not closed. Devices show them as one row and turn an action on the row into operations on single items, oldest first. Two devices can then both take from the same oldest item, so the server spills over: when the item of a consume, discard, remove, open or move is closed or has fewer packages than asked, the rest is taken from its identical items, oldest first (`created_at`, then `id`). An opened item has no identical items.  Rules per type (the item is the one with `id = data.item_id` in this household; if it does not exist the result is `rejected` `unknown_item`; any other operation than `item.add` on a closed item with no identical items left is `rejected` `item_closed`): - `item.add`: if the item exists, adds `count` to it and reopens it if it was closed   (additions are never lost); `rejected` `item_opened` if it is an opened item. If it   does not exist, creates it (unknown product or place: `unknown_product`,   `unknown_place`). A deleted place is restored (`applied`, `place_restored`). - `item.consume`, `item.discard`, `item.remove`: remove `count` packages from the   item, then from its identical items (spill-over); `applied` when all were taken,   `reduced` `insufficient_count` only if the item and its identical items together   had fewer. Counts never go below zero; an item at zero is closed. The three types   differ only for statistics (eaten, wasted, entered by mistake). - `item.open`: takes one package (or piece) from the item (or, if it is closed, from its   oldest identical item) into a new opened item `new_item_id` with `count: 1`, which   copies `counts_pieces` (`already_opened`, `id_conflict`); a given `opened_shelf_life_days` also becomes   the product's last used value. - `item.move`: moves `count` packages, with the same spill-over, to `place_id`, into   the identical item `target_item_id` if it exists (`target_mismatch` otherwise, also   when its `counts_pieces` differs) or into a new item with that id, which copies   `counts_pieces` (`same_place`, `unknown_place`, `place_deleted`,   `insufficient_count`). - `item.split`: turns an item that counts packages into one that counts pieces of   `data.units_per_package` each, trusting the value sent. An item that is not opened is   split in place (`count` x `units_per_package`, `counts_pieces` true; `new_item_id`   is not used). An opened item stays one opened piece and a new item `new_item_id`   gets the other `units_per_package - 1` unopened pieces, with the same product, place   and expiry and `created_at` set to the time the operation is applied (`id_conflict`).   `already_split` if the item already counts pieces; `item_closed` if it is closed,   with no spill-over to identical items. The pieces after the split are `count` x   `units_per_package`, or `units_per_package` for an opened item. - `item.update`, `product.update`, `place.update`: write only the fields present; the   last one received by the server wins, field by field. `item.update` never changes   count, place or product; opening fields need an opened item (`not_opened`) and   `opened_on` cannot become null (`opened_on_required`). - `product.create`: the barcode is normalized to EAN-13; a code that is not valid,   or an in-store or restricted-circulation code, is `invalid_barcode` (the device   creates such products without a barcode). If the household already has a product with   the same barcode, the two are merged: a product alias is created and the result is   `applied` `merged`. `barcode` and `name` cannot both be null (`invalid_data`).   `product.update` also rejects a barcode used by another product (`barcode_in_use`). - `place.create`, `place.delete`: a place with items that are not closed cannot be   deleted (`place_not_empty`); deleting a deleted place is `applied` with no effect.  Each `data` schema (`PlaceCreateData` ... `ItemUpdateData`) describes its rule and reason codes, and `OperationReason` lists every code; executable cases are in `api/fixtures/sync/`. 

### Example
```dart
import 'package:comelo_api/api.dart';

final api = ComeloApi().getSyncApi();
final String householdId = 38400000-8cf0-11bd-b23e-10b96e4ef00d; // String | Household id. Non-members and deleted households both receive 404.
final SyncRequest syncRequest = ; // SyncRequest | 

try {
    final response = api.syncHousehold(householdId, syncRequest);
    print(response);
} on DioException catch (e) {
    print('Exception when calling SyncApi->syncHousehold: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **householdId** | **String**| Household id. Non-members and deleted households both receive 404. | 
 **syncRequest** | [**SyncRequest**](SyncRequest.md)|  | 

### Return type

[**SyncResponse**](SyncResponse.md)

### Authorization

[bearerAuth](../README.md#bearerAuth)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

