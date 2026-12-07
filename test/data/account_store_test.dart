import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const home = 'aaaaaaaa-0000-4000-8000-000000000001';
const beach = 'aaaaaaaa-0000-4000-8000-000000000002';

HouseholdInfo household(String id, String name, {int members = 1}) =>
    HouseholdInfo(
      id: id,
      name: name,
      role: 'owner',
      notificationsMuted: false,
      memberCount: members,
    );

const anna = AccountInfo(userId: 7, name: 'Anna', email: 'anna@example.com');

const settings = AppSettings(
  locale: 'it',
  timezone: 'Europe/Rome',
  showcaseThresholdDays: 3,
  notificationsEnabled: true,
  notificationTime: '08:00',
  notificationScope: 'due_soon',
  appearance: 'system',
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late PantryStore store;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    await store.claimFor(7);
    await store.saveAccount(anna, settings);
    await store.replaceHouseholds([
      household(home, 'Home'),
      household(beach, 'Beach'),
    ]);
  });

  tearDown(() => db.close());

  test('HouseholdInfo with the same fields is equal', () {
    expect(household(home, 'Home'), household(home, 'Home'));
    expect(household(home, 'Home').hashCode, household(home, 'Home').hashCode);
    expect(household(home, 'Home'), isNot(household(home, 'Home', members: 2)));
  });

  test('removeHousehold removes rows, queue and cursor of that one', () async {
    await store.replaceServerState(home, SyncState(), 41);
    await store.replaceServerState(beach, SyncState(), 5);
    await store.enqueue(
      home,
      PendingOperation(
        id: '00000000-0000-4000-8000-000000000030',
        type: 'item.consume',
        occurredAt: '2026-12-06T09:00:00Z',
        data: {'item_id': 'x', 'count': 1},
      ),
    );

    await store.removeHousehold(home);

    expect((await store.watchHouseholds().first).map((h) => h.id), [beach]);
    expect(await store.cursor(home), isNull);
    expect(await store.pending(home), isEmpty);
    expect(await store.cursor(beach), 5);
  });

  test('upsertHousehold adds and updates', () async {
    await store.upsertHousehold(household('c', 'Cabin'));
    await store.upsertHousehold(household(home, 'Casa', members: 3));

    final all = await store.watchHouseholds().first;
    expect(all.map((h) => h.name), ['Beach', 'Cabin', 'Casa']);
    expect(all.last.memberCount, 3);
  });

  test('saveAccount without settings keeps the settings', () async {
    await store.saveAccount(
      const AccountInfo(userId: 7, name: 'Anna B', email: 'b@example.com'),
    );

    expect((await store.account())?.name, 'Anna B');
    expect((await store.watchSettings().first)?.locale, 'it');
  });

  test('saveSettings replaces the settings', () async {
    await store.saveSettings(
      AppSettings.fromJson({...settings.toJson(), 'locale': 'en'}),
    );

    expect((await store.watchSettings().first)?.locale, 'en');
  });
}
