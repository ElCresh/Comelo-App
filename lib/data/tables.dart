// Tables of the local database. The server state of each household is kept
// per household (composite keys with household_id); the queue holds the
// operations made on the device and not yet accepted by the server.

import 'package:drift/drift.dart';

/// The person the database belongs to: at most one row.
@DataClassName('AccountRecord')
class Account extends Table {
  IntColumn get userId => integer()();
  TextColumn get name => text().nullable()();
  TextColumn get email => text().nullable()();

  /// `Settings` of the contract, as JSON.
  TextColumn get settingsJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {userId};
}

@DataClassName('HouseholdRecord')
class Households extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// `owner` or `member`.
  TextColumn get role => text()();
  BoolColumn get notificationsMuted => boolean()();
  IntColumn get memberCount => integer()();

  /// Sync cursor; null until the first snapshot.
  IntColumn get cursor => integer().nullable()();

  /// UTC ISO 8601 time of the last snapshot or changes stored.
  TextColumn get lastSyncedAt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlaceRecord')
class Places extends Table {
  TextColumn get householdId => text()();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  IntColumn get position => integer()();

  /// Deleted on the server: kept because closed items refer to it and an
  /// update can restore it.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {householdId, id};
}

@DataClassName('ProductRecord')
class Products extends Table {
  TextColumn get householdId => text()();
  TextColumn get id => text()();
  TextColumn get barcode => text().nullable()();
  TextColumn get name => text().nullable()();
  TextColumn get brand => text().nullable()();
  TextColumn get packageDescription => text().nullable()();
  TextColumn get shape => text().nullable()();
  TextColumn get resolvedShape => text()();
  IntColumn get typicalShelfLifeDays => integer().nullable()();
  IntColumn get openedShelfLifeDays => integer().nullable()();
  IntColumn get unitsPerPackage => integer().nullable()();

  @override
  Set<Column> get primaryKey => {householdId, id};
}

@DataClassName('ProductAliasRecord')
class ProductAliases extends Table {
  TextColumn get householdId => text()();
  TextColumn get oldProductId => text()();
  TextColumn get productId => text()();

  @override
  Set<Column> get primaryKey => {householdId, oldProductId};
}

/// Items, closed ones included.
@DataClassName('ItemRecord')
class Items extends Table {
  TextColumn get householdId => text()();
  TextColumn get id => text()();
  TextColumn get productId => text()();
  TextColumn get placeId => text()();
  IntColumn get itemCount => integer().named('count')();
  TextColumn get expiryDate => text().nullable()();
  BoolColumn get expiryMonthOnly => boolean()();
  TextColumn get openedOn => text().nullable()();
  IntColumn get openedShelfLifeDays => integer().nullable()();
  BoolColumn get closed => boolean()();
  TextColumn get createdAt => text()();
  BoolColumn get countsPieces => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {householdId, id};
}

/// Operations made on the device, sent in the order of [seq].
@DataClassName('PendingOperationRecord')
class PendingOperations extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get id => text().unique()();
  TextColumn get householdId => text()();
  TextColumn get type => text()();
  TextColumn get occurredAt => text()();

  /// `data` of the operation, as JSON.
  TextColumn get dataJson => text()();
}

/// Local choices of the device, such as `active_household`.
@DataClassName('PreferenceRecord')
class Preferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
