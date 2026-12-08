//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'operation_reason.g.dart';

/// Why an operation was reduced, merged, restored or rejected.  | Code | Status | When | |---|---|---| | `insufficient_count` | `reduced` | fewer packages left, in the item and its identical items together, than consumed, discarded, removed or moved | | `merged` | `applied` | `product.create` merged into a product with the same barcode | | `place_restored` | `applied` | `item.add` into a deleted place, which is restored | | `unknown_item` | `rejected` | no such item in the household | | `unknown_product` | `rejected` | no such product in the household, after aliases | | `unknown_place` | `rejected` | no such place in the household | | `item_closed` | `rejected` | an operation other than `item.add` on a closed item with no identical items left | | `item_opened` | `rejected` | `item.add` on an opened item | | `already_opened` | `rejected` | `item.open` on an opened item | | `already_split` | `rejected` | `item.split` on an item that already counts pieces | | `not_opened` | `rejected` | `item.update` of opening fields on an item that is not opened | | `opened_on_required` | `rejected` | `item.update` with `opened_on: null` | | `same_place` | `rejected` | `item.move` to the source place | | `target_mismatch` | `rejected` | `item.move` into an existing item that is not identical | | `place_deleted` | `rejected` | `item.move` or `place.update` on a deleted place | | `place_not_empty` | `rejected` | `place.delete` of a place with items that are not closed | | `id_conflict` | `rejected` | an id to create is already used, in this or another household; or the operation id is used in another household (not recorded) | | `invalid_barcode` | `rejected` | the barcode is not valid, or is an in-store or restricted-circulation code | | `barcode_in_use` | `rejected` | `product.update` with a barcode used by another product | | `invalid_data` | `rejected` | `data` does not match the schema of its type, or a product with neither barcode nor name | | `unsupported_operation` | `rejected` | the `type` is not one of the operation types known to the server | 
class OperationReason extends EnumClass {

  @BuiltValueEnumConst(wireName: r'insufficient_count')
  static const OperationReason insufficientCount = _$insufficientCount;
  @BuiltValueEnumConst(wireName: r'merged')
  static const OperationReason merged = _$merged;
  @BuiltValueEnumConst(wireName: r'place_restored')
  static const OperationReason placeRestored = _$placeRestored;
  @BuiltValueEnumConst(wireName: r'unknown_item')
  static const OperationReason unknownItem = _$unknownItem;
  @BuiltValueEnumConst(wireName: r'unknown_product')
  static const OperationReason unknownProduct = _$unknownProduct;
  @BuiltValueEnumConst(wireName: r'unknown_place')
  static const OperationReason unknownPlace = _$unknownPlace;
  @BuiltValueEnumConst(wireName: r'item_closed')
  static const OperationReason itemClosed = _$itemClosed;
  @BuiltValueEnumConst(wireName: r'item_opened')
  static const OperationReason itemOpened = _$itemOpened;
  @BuiltValueEnumConst(wireName: r'already_opened')
  static const OperationReason alreadyOpened = _$alreadyOpened;
  @BuiltValueEnumConst(wireName: r'already_split')
  static const OperationReason alreadySplit = _$alreadySplit;
  @BuiltValueEnumConst(wireName: r'not_opened')
  static const OperationReason notOpened = _$notOpened;
  @BuiltValueEnumConst(wireName: r'opened_on_required')
  static const OperationReason openedOnRequired = _$openedOnRequired;
  @BuiltValueEnumConst(wireName: r'same_place')
  static const OperationReason samePlace = _$samePlace;
  @BuiltValueEnumConst(wireName: r'target_mismatch')
  static const OperationReason targetMismatch = _$targetMismatch;
  @BuiltValueEnumConst(wireName: r'place_deleted')
  static const OperationReason placeDeleted = _$placeDeleted;
  @BuiltValueEnumConst(wireName: r'place_not_empty')
  static const OperationReason placeNotEmpty = _$placeNotEmpty;
  @BuiltValueEnumConst(wireName: r'id_conflict')
  static const OperationReason idConflict = _$idConflict;
  @BuiltValueEnumConst(wireName: r'invalid_barcode')
  static const OperationReason invalidBarcode = _$invalidBarcode;
  @BuiltValueEnumConst(wireName: r'barcode_in_use')
  static const OperationReason barcodeInUse = _$barcodeInUse;
  @BuiltValueEnumConst(wireName: r'invalid_data')
  static const OperationReason invalidData = _$invalidData;
  @BuiltValueEnumConst(wireName: r'unsupported_operation')
  static const OperationReason unsupportedOperation = _$unsupportedOperation;
  @BuiltValueEnumConst(wireName: r'unknown_default_open_api', fallback: true)
  static const OperationReason unknownDefaultOpenApi = _$unknownDefaultOpenApi;

  static Serializer<OperationReason> get serializer => _$operationReasonSerializer;

  const OperationReason._(String name): super(name);

  static BuiltSet<OperationReason> get values => _$values;
  static OperationReason valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class OperationReasonMixin = Object with _$OperationReasonMixin;

