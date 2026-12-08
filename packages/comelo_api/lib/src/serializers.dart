//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:comelo_api/src/date_serializer.dart';
import 'package:comelo_api/src/model/date.dart';

import 'package:comelo_api/src/model/api_error.dart';
import 'package:comelo_api/src/model/barcode_lookup.dart';
import 'package:comelo_api/src/model/delete_account_request.dart';
import 'package:comelo_api/src/model/household_create.dart';
import 'package:comelo_api/src/model/household_summary.dart';
import 'package:comelo_api/src/model/household_update.dart';
import 'package:comelo_api/src/model/instance.dart';
import 'package:comelo_api/src/model/invitation.dart';
import 'package:comelo_api/src/model/invitation_preview.dart';
import 'package:comelo_api/src/model/invitation_summary.dart';
import 'package:comelo_api/src/model/item.dart';
import 'package:comelo_api/src/model/item_add_data.dart';
import 'package:comelo_api/src/model/item_add_data_not.dart';
import 'package:comelo_api/src/model/item_add_data_not_not.dart';
import 'package:comelo_api/src/model/item_add_operation.dart';
import 'package:comelo_api/src/model/item_consume_operation.dart';
import 'package:comelo_api/src/model/item_count_data.dart';
import 'package:comelo_api/src/model/item_discard_operation.dart';
import 'package:comelo_api/src/model/item_move_data.dart';
import 'package:comelo_api/src/model/item_move_operation.dart';
import 'package:comelo_api/src/model/item_open_data.dart';
import 'package:comelo_api/src/model/item_open_operation.dart';
import 'package:comelo_api/src/model/item_remove_operation.dart';
import 'package:comelo_api/src/model/item_split_data.dart';
import 'package:comelo_api/src/model/item_split_operation.dart';
import 'package:comelo_api/src/model/item_update_data.dart';
import 'package:comelo_api/src/model/item_update_operation.dart';
import 'package:comelo_api/src/model/member.dart';
import 'package:comelo_api/src/model/membership_update.dart';
import 'package:comelo_api/src/model/operation.dart';
import 'package:comelo_api/src/model/operation_envelope.dart';
import 'package:comelo_api/src/model/operation_reason.dart';
import 'package:comelo_api/src/model/operation_result.dart';
import 'package:comelo_api/src/model/owner_transfer.dart';
import 'package:comelo_api/src/model/place.dart';
import 'package:comelo_api/src/model/place_create_data.dart';
import 'package:comelo_api/src/model/place_create_operation.dart';
import 'package:comelo_api/src/model/place_delete_data.dart';
import 'package:comelo_api/src/model/place_delete_operation.dart';
import 'package:comelo_api/src/model/place_type.dart';
import 'package:comelo_api/src/model/place_update_data.dart';
import 'package:comelo_api/src/model/place_update_operation.dart';
import 'package:comelo_api/src/model/product.dart';
import 'package:comelo_api/src/model/product_alias.dart';
import 'package:comelo_api/src/model/product_create_data.dart';
import 'package:comelo_api/src/model/product_create_operation.dart';
import 'package:comelo_api/src/model/product_proposal.dart';
import 'package:comelo_api/src/model/product_search.dart';
import 'package:comelo_api/src/model/product_update_data.dart';
import 'package:comelo_api/src/model/product_update_operation.dart';
import 'package:comelo_api/src/model/register_request.dart';
import 'package:comelo_api/src/model/role.dart';
import 'package:comelo_api/src/model/settings.dart';
import 'package:comelo_api/src/model/shape.dart';
import 'package:comelo_api/src/model/snapshot.dart';
import 'package:comelo_api/src/model/sync_changes.dart';
import 'package:comelo_api/src/model/sync_changes_deleted.dart';
import 'package:comelo_api/src/model/sync_request.dart';
import 'package:comelo_api/src/model/sync_response.dart';
import 'package:comelo_api/src/model/token_request.dart';
import 'package:comelo_api/src/model/token_response.dart';
import 'package:comelo_api/src/model/user.dart';
import 'package:comelo_api/src/model/user_update.dart';
import 'package:comelo_api/src/model/validation_error.dart';

part 'serializers.g.dart';

@SerializersFor([
  ApiError,
  BarcodeLookup,
  DeleteAccountRequest,
  HouseholdCreate,
  HouseholdSummary,
  HouseholdUpdate,
  Instance,
  Invitation,
  InvitationPreview,
  InvitationSummary,
  Item,
  ItemAddData,
  ItemAddDataNot,
  ItemAddDataNotNot,
  ItemAddOperation,
  ItemConsumeOperation,
  ItemCountData,
  ItemDiscardOperation,
  ItemMoveData,
  ItemMoveOperation,
  ItemOpenData,
  ItemOpenOperation,
  ItemRemoveOperation,
  ItemSplitData,
  ItemSplitOperation,
  ItemUpdateData,
  ItemUpdateOperation,
  Member,
  MembershipUpdate,
  Operation,
  OperationEnvelope,
  OperationReason,
  OperationResult,
  OwnerTransfer,
  Place,
  PlaceCreateData,
  PlaceCreateOperation,
  PlaceDeleteData,
  PlaceDeleteOperation,
  PlaceType,
  PlaceUpdateData,
  PlaceUpdateOperation,
  Product,
  ProductAlias,
  ProductCreateData,
  ProductCreateOperation,
  ProductProposal,
  ProductSearch,
  ProductUpdateData,
  ProductUpdateOperation,
  RegisterRequest,
  Role,
  Settings,
  Shape,
  Snapshot,
  SyncChanges,
  SyncChangesDeleted,
  SyncRequest,
  SyncResponse,
  TokenRequest,
  TokenResponse,
  User,
  UserUpdate,
  ValidationError,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Item)]),
        () => ListBuilder<Item>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Place)]),
        () => ListBuilder<Place>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OperationResult)]),
        () => ListBuilder<OperationResult>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(InvitationSummary)]),
        () => ListBuilder<InvitationSummary>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Member)]),
        () => ListBuilder<Member>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(HouseholdSummary)]),
        () => ListBuilder<HouseholdSummary>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Product)]),
        () => ListBuilder<Product>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ProductProposal)]),
        () => ListBuilder<ProductProposal>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(ProductAlias)]),
        () => ListBuilder<ProductAlias>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(OperationEnvelope)]),
        () => ListBuilder<OperationEnvelope>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(String)]),
        () => ListBuilder<String>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(String)])]),
        () => MapBuilder<String, BuiltList<String>>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
