import 'dart:async';

import 'package:comelo/app.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/notifications/notification_scheduler.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/use_soon_screen.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import '../support/pantry_app.dart';

const _lake = 'aaaaaaaa-0000-4000-8000-000000000002';

const _households = [
  HouseholdInfo(
    id: pantryHome,
    name: 'Home',
    role: 'owner',
    notificationsMuted: false,
    memberCount: 1,
  ),
  HouseholdInfo(
    id: _lake,
    name: 'Lake house',
    role: 'owner',
    notificationsMuted: false,
    memberCount: 1,
  ),
];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tzdata.initializeTimeZones);

  testWidgets('a tapped notification shows the use soon page of its '
      'household', (tester) async {
    final app = PantryApp();
    await app.start(
      tester,
      SyncState(),
      wholeApp: true,
      households: _households,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ComeloApp)),
    );
    expect(container.read(activeHouseholdProvider).value?.id, pantryHome);
    // A page open on top of the pantry.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Text('On top')),
    );
    await settle(tester);
    expect(find.text('On top'), findsOneWidget);

    container.read(notificationTapProvider.notifier).open(_lake);
    await settle(tester);

    expect(container.read(activeHouseholdProvider).value?.id, _lake);
    expect(find.text('On top'), findsNothing);
    expect(find.byType(UseSoonScreen), findsOneWidget);
    expect(container.read(notificationTapProvider), isNull);
    await app.stop(tester);
  });

  testWidgets('a notification of a household no longer there opens the '
      'pantry as it is', (tester) async {
    final app = PantryApp();
    await app.start(
      tester,
      SyncState(),
      wholeApp: true,
      households: _households,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ComeloApp)),
    );

    container
        .read(notificationTapProvider.notifier)
        .open('aaaaaaaa-0000-4000-8000-000000000009');
    await settle(tester);

    expect(container.read(activeHouseholdProvider).value?.id, pantryHome);
    expect(container.read(notificationTapProvider), isNull);
    await app.stop(tester);
  });

  testWidgets('households that cannot be read still close the pages on top', (
    tester,
  ) async {
    final households = StreamController<List<HouseholdInfo>>();
    addTearDown(households.close);
    households.add(_households);
    final app = PantryApp();
    await app.start(
      tester,
      SyncState(),
      wholeApp: true,
      households: _households,
      overrides: [householdsProvider.overrideWith((ref) => households.stream)],
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ComeloApp)),
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Text('On top')),
    );
    await settle(tester);
    households.addError(StateError('The households could not be read'));
    await settle(tester);

    container.read(notificationTapProvider.notifier).open(_lake);
    await settle(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('On top'), findsNothing);
    expect(container.read(activeHouseholdProvider).value?.id, pantryHome);
    expect(container.read(notificationTapProvider), isNull);
    await app.stop(tester);
  });
}
