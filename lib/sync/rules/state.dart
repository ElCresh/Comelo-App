// Household state as the sync rules see it, in the format of
// api/fixtures/sync/fixture.schema.json of Comelo-Shared. JSON keys are the
// keys of the API contract. Dates are kept as the strings received.

int? _int(Object? value) => (value as num?)?.toInt();

List<T> _list<T>(Object? json, T Function(Map<String, Object?>) fromJson) =>
    List.unmodifiable([
      for (final entry in json as List<Object?>)
        fromJson(Map<String, Object?>.from(entry as Map)),
    ]);

List<String> _strings(Object? json) =>
    List.unmodifiable([for (final id in json as List<Object?>) id as String]);

class PlaceRow {
  const PlaceRow({
    required this.id,
    required this.name,
    required this.type,
    required this.position,
  });

  factory PlaceRow.fromJson(Map<String, Object?> json) => PlaceRow(
    id: json['id'] as String,
    name: json['name'] as String,
    type: json['type'] as String,
    position: _int(json['position'])!,
  );

  final String id;
  final String name;

  /// `fridge`, `freezer`, `pantry` or `other`.
  final String type;
  final int position;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'position': position,
  };
}

class ProductRow {
  const ProductRow({
    required this.id,
    required this.barcode,
    required this.name,
    required this.brand,
    required this.packageDescription,
    required this.shape,
    required this.resolvedShape,
    required this.typicalShelfLifeDays,
    required this.openedShelfLifeDays,
    this.unitsPerPackage,
    this.offShape,
    this.hasOffShape = false,
  });

  factory ProductRow.fromJson(Map<String, Object?> json) => ProductRow(
    id: json['id'] as String,
    barcode: json['barcode'] as String?,
    name: json['name'] as String?,
    brand: json['brand'] as String?,
    packageDescription: json['package_description'] as String?,
    shape: json['shape'] as String?,
    resolvedShape: json['resolved_shape'] as String,
    typicalShelfLifeDays: _int(json['typical_shelf_life_days']),
    openedShelfLifeDays: _int(json['opened_shelf_life_days']),
    unitsPerPackage: _int(json['units_per_package']),
    offShape: json['off_shape'] as String?,
    hasOffShape: json.containsKey('off_shape'),
  );

  final String id;
  final String? barcode;
  final String? name;
  final String? brand;
  final String? packageDescription;
  final String? shape;
  final String resolvedShape;
  final int? typicalShelfLifeDays;
  final int? openedShelfLifeDays;

  /// Pieces in one package (1 to 99); null when not decided, which behaves
  /// as 1.
  final int? unitsPerPackage;

  /// Shape derived from Open Food Facts data: the fixture-only field
  /// `off_shape`, written back by [toJson] only when [hasOffShape].
  final String? offShape;
  final bool hasOffShape;

  Map<String, Object?> toJson() => {
    'id': id,
    'barcode': barcode,
    'name': name,
    'brand': brand,
    'package_description': packageDescription,
    'shape': shape,
    'resolved_shape': resolvedShape,
    'typical_shelf_life_days': typicalShelfLifeDays,
    'opened_shelf_life_days': openedShelfLifeDays,
    'units_per_package': unitsPerPackage,
    if (hasOffShape) 'off_shape': offShape,
  };
}

class ItemRow {
  const ItemRow({
    required this.id,
    required this.productId,
    required this.placeId,
    required this.count,
    required this.expiryDate,
    required this.expiryMonthOnly,
    required this.openedOn,
    required this.openedShelfLifeDays,
    required this.closed,
    required this.createdAt,
    this.countsPieces = false,
  });

  factory ItemRow.fromJson(Map<String, Object?> json) => ItemRow(
    id: json['id'] as String,
    productId: json['product_id'] as String,
    placeId: json['place_id'] as String,
    count: _int(json['count'])!,
    expiryDate: json['expiry_date'] as String?,
    expiryMonthOnly: json['expiry_month_only'] as bool,
    openedOn: json['opened_on'] as String?,
    openedShelfLifeDays: _int(json['opened_shelf_life_days']),
    closed: json['closed'] as bool,
    createdAt: json['created_at'] as String,
    countsPieces: json['counts_pieces'] as bool? ?? false,
  );

  final String id;
  final String productId;
  final String placeId;
  final int count;

  /// `YYYY-MM-DD`; the first day of the month when [expiryMonthOnly].
  final String? expiryDate;
  final bool expiryMonthOnly;

  /// `YYYY-MM-DD`.
  final String? openedOn;
  final int? openedShelfLifeDays;
  final bool closed;

  /// Server time of creation, as received.
  final String createdAt;

  /// Whether [count] counts pieces rather than packages.
  final bool countsPieces;

  Map<String, Object?> toJson() => {
    'id': id,
    'product_id': productId,
    'place_id': placeId,
    'count': count,
    'expiry_date': expiryDate,
    'expiry_month_only': expiryMonthOnly,
    'opened_on': openedOn,
    'opened_shelf_life_days': openedShelfLifeDays,
    'closed': closed,
    'created_at': createdAt,
    'counts_pieces': countsPieces,
  };
}

class ProductAliasRow {
  const ProductAliasRow({required this.oldProductId, required this.productId});

  factory ProductAliasRow.fromJson(Map<String, Object?> json) =>
      ProductAliasRow(
        oldProductId: json['old_product_id'] as String,
        productId: json['product_id'] as String,
      );

  final String oldProductId;
  final String productId;

  Map<String, Object?> toJson() => {
    'old_product_id': oldProductId,
    'product_id': productId,
  };
}

class SyncState {
  SyncState({
    List<PlaceRow> places = const [],
    List<PlaceRow> deletedPlaces = const [],
    List<ProductRow> products = const [],
    List<ItemRow> items = const [],
    List<ProductAliasRow> productAliases = const [],
    List<String> appliedOperationIds = const [],
    List<String> otherHouseholdIds = const [],
  }) : places = List.unmodifiable(places),
       deletedPlaces = List.unmodifiable(deletedPlaces),
       products = List.unmodifiable(products),
       items = List.unmodifiable(items),
       productAliases = List.unmodifiable(productAliases),
       appliedOperationIds = List.unmodifiable(appliedOperationIds),
       otherHouseholdIds = List.unmodifiable(otherHouseholdIds);

  factory SyncState.fromJson(Map<String, Object?> json) => SyncState(
    places: _list(json['places'], PlaceRow.fromJson),
    deletedPlaces: _list(json['deleted_places'], PlaceRow.fromJson),
    products: _list(json['products'], ProductRow.fromJson),
    items: _list(json['items'], ItemRow.fromJson),
    productAliases: _list(json['product_aliases'], ProductAliasRow.fromJson),
    appliedOperationIds: _strings(json['applied_operation_ids']),
    otherHouseholdIds: _strings(json['other_household_ids']),
  );

  /// Places that are not deleted.
  final List<PlaceRow> places;

  /// Deleted places, kept because closed items still refer to them.
  final List<PlaceRow> deletedPlaces;
  final List<ProductRow> products;

  /// Items, closed ones included.
  final List<ItemRow> items;
  final List<ProductAliasRow> productAliases;

  /// Ids of the operations recorded (applied, reduced or rejected).
  final List<String> appliedOperationIds;

  /// Entity and operation ids already used by another household.
  final List<String> otherHouseholdIds;

  Map<String, Object?> toJson() => {
    'places': [for (final p in places) p.toJson()],
    'deleted_places': [for (final p in deletedPlaces) p.toJson()],
    'products': [for (final p in products) p.toJson()],
    'items': [for (final i in items) i.toJson()],
    'product_aliases': [for (final a in productAliases) a.toJson()],
    'applied_operation_ids': [...appliedOperationIds],
    'other_household_ids': [...otherHouseholdIds],
  };
}

/// An operation made on a device, in the format of `Operation`.
class PendingOperation {
  PendingOperation({
    required this.id,
    required this.type,
    required this.occurredAt,
    required Map<String, Object?> data,
  }) : data = Map.unmodifiable(data);

  factory PendingOperation.fromJson(Map<String, Object?> json) =>
      PendingOperation(
        id: json['id'] as String,
        type: json['type'] as String,
        occurredAt: json['occurred_at'] as String,
        data: Map<String, Object?>.from(json['data'] as Map),
      );

  final String id;
  final String type;

  /// Device time, as an ISO 8601 date-time.
  final String occurredAt;
  final Map<String, Object?> data;

  Map<String, Object?> toJson() => {
    'id': id,
    'type': type,
    'occurred_at': occurredAt,
    'data': {...data},
  };
}

enum OperationStatus { applied, reduced, rejected, duplicate }

/// The result of one operation, in the format of `OperationResult`.
class OperationOutcome {
  const OperationOutcome({
    required this.operationId,
    required this.status,
    this.reason,
    this.operationType,
    this.pieceShape,
  });

  factory OperationOutcome.fromJson(Map<String, Object?> json) =>
      OperationOutcome(
        operationId: json['operation_id'] as String,
        status: OperationStatus.values.byName(json['status'] as String),
        reason: json['reason'] as String?,
      );

  final String operationId;
  final OperationStatus status;

  /// An `OperationReason` code, or null.
  final String? reason;

  /// The type of the operation, set on this phone from the queue; not part
  /// of the answer of the server.
  final String? operationType;

  /// The resolved shape of the product when the operation was on items that
  /// count pieces (it names them); null for packages. Set on this phone.
  final String? pieceShape;

  /// This outcome with what this phone knows of the operation.
  OperationOutcome describedBy({String? operationType, String? pieceShape}) =>
      OperationOutcome(
        operationId: operationId,
        status: status,
        reason: reason,
        operationType: operationType,
        pieceShape: pieceShape,
      );

  Map<String, Object?> toJson() => {
    'operation_id': operationId,
    'status': status.name,
    if (reason != null) 'reason': reason,
  };
}
