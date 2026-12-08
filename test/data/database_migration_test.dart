import 'dart:io';

import 'package:comelo/data/database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('comelo_migration_');
    file = File('${dir.path}/comelo.sqlite');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  /// Writes a database as version 1 left it: the current schema without the
  /// two columns of version 2, `user_version` 1, one product and one item.
  void writeVersion1(dynamic db) {
    db.execute('''
CREATE TABLE products (
  household_id TEXT NOT NULL,
  id TEXT NOT NULL,
  barcode TEXT NULL,
  name TEXT NULL,
  brand TEXT NULL,
  package_description TEXT NULL,
  shape TEXT NULL,
  resolved_shape TEXT NOT NULL,
  typical_shelf_life_days INTEGER NULL,
  opened_shelf_life_days INTEGER NULL,
  PRIMARY KEY (household_id, id)
)''');
    db.execute('''
CREATE TABLE items (
  household_id TEXT NOT NULL,
  id TEXT NOT NULL,
  product_id TEXT NOT NULL,
  place_id TEXT NOT NULL,
  count INTEGER NOT NULL,
  expiry_date TEXT NULL,
  expiry_month_only INTEGER NOT NULL CHECK (expiry_month_only IN (0, 1)),
  opened_on TEXT NULL,
  opened_shelf_life_days INTEGER NULL,
  closed INTEGER NOT NULL CHECK (closed IN (0, 1)),
  created_at TEXT NOT NULL,
  PRIMARY KEY (household_id, id)
)''');
    db.execute(
      "INSERT INTO products VALUES ('$home', 'p1', '8001234567890', "
      "'Yogurt', 'Brand', '2 x 125 g', NULL, 'jar', 10, 3)",
    );
    db.execute(
      "INSERT INTO items VALUES ('$home', 'i1', 'p1', 'pl1', 2, "
      "'2026-12-20', 0, NULL, NULL, 0, '2026-12-01T10:00:00Z')",
    );
    db.execute('PRAGMA user_version = 1');
  }

  test('migrating from version 1 keeps rows and sets the defaults', () async {
    // The setup runs when the file is opened, before drift checks the
    // version, so the upgrade runs on a real version 1 file.
    final db = AppDatabase(NativeDatabase(file, setup: writeVersion1));
    addTearDown(db.close);

    final product = await db.select(db.products).getSingle();
    expect(product.id, 'p1');
    expect(product.barcode, '8001234567890');
    expect(product.name, 'Yogurt');
    expect(product.packageDescription, '2 x 125 g');
    expect(product.resolvedShape, 'jar');
    expect(product.typicalShelfLifeDays, 10);
    expect(product.openedShelfLifeDays, 3);
    expect(product.unitsPerPackage, isNull);

    final item = await db.select(db.items).getSingle();
    expect(item.id, 'i1');
    expect(item.itemCount, 2);
    expect(item.expiryDate, '2026-12-20');
    expect(item.closed, isFalse);
    expect(item.createdAt, '2026-12-01T10:00:00Z');
    expect(item.countsPieces, isFalse);

    // The new columns are writable after the upgrade.
    await db.customStatement(
      'UPDATE products SET units_per_package = 2; '
      'UPDATE items SET counts_pieces = 1',
    );
    expect((await db.select(db.products).getSingle()).unitsPerPackage, 2);
    expect((await db.select(db.items).getSingle()).countsPieces, isTrue);
  });
}
