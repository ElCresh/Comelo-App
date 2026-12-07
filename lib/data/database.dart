import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Account,
    Households,
    Places,
    Products,
    ProductAliases,
    Items,
    PendingOperations,
    Preferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The database file of the app, in the application documents directory.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'comelo'));

  @override
  int get schemaVersion => 1;
}
