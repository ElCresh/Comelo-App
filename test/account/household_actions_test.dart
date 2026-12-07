import 'dart:async';

import 'package:comelo/account/household_actions.dart';
import 'package:comelo/account/session.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_session.dart';
import '../support/household_api.dart';
import '../support/pantry_app.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late PantryStore store;
  late FakeHouseholdApi api;
  late ProviderContainer container;
  late FakeSession session;

  Future<void> start(List<HouseholdInfo> households) async {
    db = AppDatabase(NativeDatabase.memory());
    store = PantryStore(db);
    await store.claimFor(pantryAccount.userId);
    await store.saveAccount(pantryAccount, pantrySettings);
    await store.replaceHouseholds(households);
    api = FakeHouseholdApi();
    session = FakeSession(const SignedInState(pantryAccount));
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        accountApiProvider.overrideWithValue(PantryAccountApi()),
        householdApiProvider.overrideWithValue(api),
        sessionProvider.overrideWith(() => session),
        tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
        syncEngineProvider.overrideWithValue(SyncedEngine()),
      ],
    );
    container.read(sessionProvider);
    container.listen(activeHouseholdProvider, (_, _) {});
    await container.read(activeHouseholdProvider.future);
  }

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  HouseholdActions actions() => container.read(householdActionsProvider);

  Future<List<String>> storedIds() async => [
    for (final h in await store.watchHouseholds().first) h.id,
  ];

  Future<HouseholdInfo?> active() async {
    await pumpEventQueue();
    return container.read(activeHouseholdProvider).valueOrNull;
  }

  group('leave', () {
    test('the active household goes, and the other one is shown', () async {
      await start([homeHousehold, beachHousehold]);
      await container.read(activeHouseholdProvider.notifier).choose(pantryHome);
      expect((await active())!.id, pantryHome);

      final outcome = await actions().leave(homeHousehold);

      expect(outcome, isA<HouseholdDone>());
      expect(api.calls, ['removeMember $pantryHome ${pantryAccount.userId}']);
      expect(await storedIds(), [beachHome]);
      expect((await active())!.id, beachHome);
      // Coming back later does not make it the chosen one again.
      expect(await store.preference(activeHouseholdKey), isNull);
    });

    test('leaving the only household leaves none', () async {
      await start([homeHousehold]);

      final outcome = await actions().leave(homeHousehold);

      expect(outcome, isA<HouseholdDone>());
      expect(await storedIds(), isEmpty);
      expect(await active(), isNull);
    });

    test('the last member is refused with its own message', () async {
      await start([homeHousehold]);
      api.failure = const ServerFailure(409, 'last_member');

      final outcome = await actions().leave(homeHousehold);

      expect((outcome as HouseholdRefused).arbKey, 'householdLastMember');
      expect(await storedIds(), [pantryHome]);
    });

    test('a household already left is removed without a notice', () async {
      await start([homeHousehold, beachHousehold]);
      api.failure = const NotFoundFailure();

      final outcome = await actions().leave(homeHousehold);

      expect(outcome, isA<HouseholdDone>());
      expect(await storedIds(), [beachHome]);
      expect(container.read(householdGoneNoticesProvider), isEmpty);
    });
  });

  group('delete', () {
    test('offline: nothing changes', () async {
      await start([homeHousehold, beachHousehold]);
      api.failure = const NetworkFailure();

      final outcome = await actions().delete(beachHousehold);

      expect(outcome, isA<HouseholdOffline>());
      expect(await storedIds(), [beachHome, pantryHome]);
    });

    test('the household is removed from the device', () async {
      await start([homeHousehold, beachHousehold]);

      final outcome = await actions().delete(beachHousehold);

      expect(outcome, isA<HouseholdDone>());
      expect(api.calls, ['delete $beachHome']);
      expect(await storedIds(), [pantryHome]);
    });
  });

  group('changes stored from the answer', () {
    test('create stores the new household', () async {
      await start([homeHousehold]);

      final outcome = await actions().create('Office');

      expect(outcome, isA<HouseholdDone>());
      final names = [
        for (final h in await store.watchHouseholds().first) h.name,
      ];
      expect(names, ['Home', 'Office']);
    });

    test('rename stores the name the server answers with', () async {
      await start([homeHousehold]);

      await actions().rename(homeHousehold, 'Flat');

      expect((await store.watchHouseholds().first).single.name, 'Flat');
    });

    test('a refused name is told, and the name stays', () async {
      await start([homeHousehold]);
      api.failure = const ValidationFailure(null, {
        'name': ['The name field is required.'],
      });

      final outcome = await actions().rename(homeHousehold, ' ');

      expect((outcome as HouseholdRefused).arbKey, 'householdErrorName');
      expect((await store.watchHouseholds().first).single.name, 'Home');
    });

    test('mute stores the membership', () async {
      await start([homeHousehold]);

      await actions().setMuted(homeHousehold, true);

      expect(
        (await store.watchHouseholds().first).single.notificationsMuted,
        isTrue,
      );
    });

    test('transferring the ownership makes the person a member', () async {
      await start([beachHousehold]);

      await actions().transferOwnership(beachHousehold, 8);

      expect((await store.watchHouseholds().first).single.role, 'member');
    });

    test('removing a member counts one member less', () async {
      await start([beachHousehold]);

      await actions().removeMember(beachHousehold, 8);

      expect(api.calls, ['removeMember $beachHome 8']);
      expect((await store.watchHouseholds().first).single.memberCount, 2);
    });

    test('invite answers with the link', () async {
      await start([homeHousehold]);

      final outcome = await actions().invite(homeHousehold);

      expect((outcome as HouseholdDone).invitation!.url, inviteUrl);
    });

    test('the details store the member count the server tells', () async {
      await start([beachHousehold]);
      api.membersOf[beachHome] = [
        meAs('owner'),
        member(9, 'Marco', DateTime.utc(2026, 12, 2)),
        member(8, 'Giulia', DateTime.utc(2026, 3, 12)),
        member(7, 'Paolo', DateTime.utc(2026, 3, 12)),
        member(6, 'Lucia', DateTime.utc(2026, 5, 1)),
      ];

      final outcome = await actions().details(beachHousehold);

      final details = (outcome as HouseholdDone).details!;
      expect(details.nextOwner(pantryAccount.userId)!.name, 'Paolo');
      expect(api.calls, contains('invitations $beachHome'));
      expect((await store.watchHouseholds().first).single.memberCount, 5);
    });
  });

  group('failures', () {
    test('a household the person was removed from is gone', () async {
      await start([homeHousehold, beachHousehold]);
      api.failure = const NotFoundFailure();

      final outcome = await actions().rename(beachHousehold, 'Sea');

      expect((outcome as HouseholdRefused).arbKey, 'householdNotMember');
      expect(await storedIds(), [pantryHome]);
      expect(
        container.read(householdGoneNoticesProvider).single.householdName,
        'Beach house',
      );
      expect((await active())!.id, pantryHome);
    });

    PendingOperation queued() => PendingOperation(
      id: 'eeeeeeee-0000-4000-8000-000000000005',
      type: 'place.update',
      occurredAt: '2026-12-06T09:00:00Z',
      data: const {'place_id': 'ffffffff-0000-4000-8000-000000000006'},
    );

    Future<void> expectKept(HouseholdOutcome outcome, String arbKey) async {
      expect((outcome as HouseholdRefused).arbKey, arbKey);
      expect(arbKey, isNot('householdNotMember'));
      expect(await storedIds(), [beachHome]);
      expect((await store.watchHouseholds().first).single, beachHousehold);
      expect(
        (await store.pending(beachHome, limit: null)).single.id,
        queued().id,
      );
      expect(container.read(householdGoneNoticesProvider), isEmpty);
    }

    test('a member already gone keeps the household and its queue', () async {
      await start([beachHousehold]);
      await store.enqueue(beachHome, queued());
      api.failure = const NotFoundFailure();

      final outcome = await actions().removeMember(beachHousehold, 8);

      await expectKept(outcome, 'householdMemberGone');
    });

    test('no longer the owner keeps the household and its queue', () async {
      await start([beachHousehold]);
      await store.enqueue(beachHome, queued());
      api.failure = const NotFoundFailure();

      final outcome = await actions().transferOwnership(beachHousehold, 8);

      await expectKept(outcome, 'householdNoLongerOwner');
    });

    test('a new owner who is no longer a member is told so', () async {
      await start([beachHousehold]);
      await store.enqueue(beachHome, queued());
      api.failure = const ValidationFailure(null, {
        'user_id': ['The person is not a member of this household.'],
      });

      final outcome = await actions().transferOwnership(beachHousehold, 8);

      await expectKept(outcome, 'householdMemberGone');
    });

    test('an invitation no longer pending keeps the household', () async {
      await start([beachHousehold]);
      await store.enqueue(beachHome, queued());
      api.failure = const NotFoundFailure();

      final outcome = await actions().revokeInvitation(beachHousehold, 'i1');

      await expectKept(outcome, 'householdInvitationGone');
    });

    test('a 403 tells that only the owner can do it', () async {
      await start([beachHousehold]);
      api.failure = const ServerFailure(403, null);

      final outcome = await actions().removeMember(beachHousehold, 8);

      expect((outcome as HouseholdRefused).arbKey, 'householdForbidden');
      expect((await store.watchHouseholds().first).single.memberCount, 3);
    });

    test('a refused token ends the session', () async {
      await start([homeHousehold]);
      api.failure = const UnauthenticatedFailure();

      final outcome = await actions().setMuted(homeHousehold, true);

      expect(outcome, isA<HouseholdFailed>());
      expect(container.read(sessionProvider), isA<SignedOutState>());
    });

    test('signing out while leaving removes nothing more', () async {
      await start([homeHousehold]);
      final gate = Completer<void>();
      api.gate = gate;
      final leaving = actions().leave(homeHousehold);
      await pumpEventQueue();

      await session.signOut();
      await store.claimFor(pantryAccount.userId);
      await store.replaceHouseholds([homeHousehold]);
      gate.complete();

      expect(await leaving, isA<HouseholdFailed>());
      expect(await storedIds(), [pantryHome]);
    });

    test('an unexpected error is a failure', () async {
      await start([homeHousehold]);
      api.failures['create'] = StateError('broken');

      expect(await actions().create('Office'), isA<HouseholdFailed>());
      expect(await storedIds(), [pantryHome]);
    });
  });
}
