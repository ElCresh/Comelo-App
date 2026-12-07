import 'dart:async';

import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/screens/household_picker_screen.dart';
import 'package:comelo/ui/screens/settings/household_screen.dart';
import 'package:comelo/ui/screens/settings/households_section.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/household_api.dart';
import '../../../support/pantry_app.dart';
import '../../../support/settings_app.dart';

void main() {
  setUpSettingsTests();

  late FakeHouseholdApi api;
  late List<String> shared;

  /// The list of households, with [households] stored; [members] are the
  /// members of the beach house.
  Future<void> start(
    WidgetTester tester,
    SettingsApp app, {
    List<HouseholdInfo> households = const [homeHousehold, beachHousehold],
    List<MemberInfo>? members,
    Widget home = const HouseholdsSection(),
    Locale locale = const Locale('en'),
    double scale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    api = FakeHouseholdApi();
    if (members != null) api.membersOf[beachHome] = members;
    shared = [];
    await app.start(
      tester,
      home,
      locale: locale,
      scale: scale,
      brightness: brightness,
      households: households,
      overrides: [
        householdApiProvider.overrideWithValue(api),
        shareProvider.overrideWithValue((text) async => shared.add(text)),
      ],
    );
  }

  Future<void> openBeach(WidgetTester tester) async {
    await tapVisible(
      tester,
      find.byKey(const ValueKey('household-$beachHome')),
    );
  }

  Future<void> openHome(WidgetTester tester) async {
    await tapVisible(
      tester,
      find.byKey(const ValueKey('household-$pantryHome')),
    );
  }

  ComeloRaisedButton button(WidgetTester tester, String key) =>
      tester.widget<ComeloRaisedButton>(find.byKey(ValueKey(key)));

  final owners = [
    meAs('owner'),
    member(9, 'Marco', DateTime.utc(2026, 12, 2)),
    member(8, 'Giulia', DateTime.utc(2026, 3, 12)),
  ];

  settingsTest('lists the households, the one in use marked', (
    tester,
    app,
  ) async {
    await start(tester, app);

    expect(find.text('Beach house'), findsOneWidget);
    expect(find.text('Owner · 3 members'), findsOneWidget);
    expect(find.text('Owner · 1 member'), findsOneWidget);
    expect(find.text('In use'), findsOneWidget);
  });

  settingsTest('a new household is created on the server and stored', (
    tester,
    app,
  ) async {
    await start(tester, app);

    await tapVisible(tester, find.byKey(const ValueKey('households-new')));
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('household-new-name')),
        matching: find.byType(EditableText),
      ),
      'Office',
    );
    await tapVisible(tester, find.byKey(const ValueKey('household-create')));

    expect(api.calls, ['create Office']);
    expect(find.text('Office'), findsOneWidget);
  });

  settingsTest('the last member cannot leave, and is told why', (
    tester,
    app,
  ) async {
    await start(tester, app);
    final l10n = await l10nFor(const Locale('en'));

    await openHome(tester);

    expect(button(tester, 'household-leave').onPressed, isNull);
    expect(button(tester, 'household-delete').onPressed, isNotNull);
    await tester.ensureVisible(find.text(l10n.householdLastMember));
    expect(find.text(l10n.householdLastMember), findsOneWidget);
  });

  settingsTest('a member sees no rename, no invitations, no remove', (
    tester,
    app,
  ) async {
    await start(
      tester,
      app,
      households: [
        homeHousehold,
        beachHousehold.copyWith(role: 'member'),
      ],
      members: [
        MemberInfo(
          userId: 5,
          name: 'Lucia',
          role: 'owner',
          joinedAt: DateTime.utc(2025, 1, 1),
        ),
        meAs('member'),
        member(8, 'Giulia', DateTime.utc(2026, 3, 12)),
      ],
    );
    final l10n = await l10nFor(const Locale('en'));

    await openBeach(tester);

    expect(find.text('Lucia'), findsOneWidget);
    expect(find.byKey(const ValueKey('household-name')), findsNothing);
    expect(find.byKey(const ValueKey('household-invite')), findsNothing);
    expect(find.byKey(const ValueKey('household-delete')), findsNothing);
    expect(find.text(l10n.householdRemove), findsNothing);
    expect(find.text(l10n.householdMakeOwner), findsNothing);
    expect(find.text(l10n.householdOwnerOnly), findsOneWidget);
    expect(button(tester, 'household-leave').onPressed, isNotNull);
    expect(api.calls, isNot(contains('invitations $beachHome')));
  });

  settingsTest('inviting creates a link and shares it', (tester, app) async {
    await start(tester, app, members: owners);

    await openBeach(tester);
    await tapVisible(tester, find.byKey(const ValueKey('household-invite')));

    expect(api.calls, contains('createInvitation $beachHome'));
    expect(shared.single, contains(inviteUrl));
    expect(shared.single, contains('Beach house'));
  });

  settingsTest('a pending invitation shows when it expires and is revoked', (
    tester,
    app,
  ) async {
    await start(tester, app, members: owners);
    api.invitationsOf[beachHome] = [
      InvitationInfo(id: 'i1', expiresAt: DateTime.utc(2026, 12, 14, 17, 30)),
    ];

    await openBeach(tester);

    // 18:30 in Rome, the time zone of the account.
    expect(find.text('Expires on December 14, 2026 at 18:30'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('revoke-i1')));
    expect(api.calls, contains('revokeInvitation $beachHome i1'));
  });

  settingsTest('leaving as the owner names who becomes the owner', (
    tester,
    app,
  ) async {
    await start(tester, app, members: owners);
    final l10n = await l10nFor(const Locale('en'));

    await openBeach(tester);
    expect(find.text(l10n.householdNextOwner('Giulia')), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('household-leave')));

    expect(
      find.text(l10n.householdLeaveBodyOwner('Beach house', 'Giulia')),
      findsOneWidget,
    );
    await tapVisible(
      tester,
      find.byKey(const ValueKey('confirm-sheet-confirm')),
    );

    expect(api.calls, contains('removeMember $beachHome 1'));
    // The household is gone: the page closes on the list.
    expect(find.byType(HouseholdScreen), findsNothing);
    expect(find.text('Beach house'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  settingsTest('deleting offline changes nothing and says so', (
    tester,
    app,
  ) async {
    await start(tester, app, members: owners);
    final l10n = await l10nFor(const Locale('en'));

    await openBeach(tester);
    api.failure = const NetworkFailure();
    await tapVisible(tester, find.byKey(const ValueKey('household-delete')));
    expect(find.text(l10n.householdDeleteBody('Beach house')), findsOneWidget);
    await tapVisible(
      tester,
      find.byKey(const ValueKey('confirm-sheet-confirm')),
    );

    expect(find.byType(HouseholdScreen), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.householdOffline));
    expect(find.text(l10n.householdOffline), findsOneWidget);
  });

  settingsTest('muting stores what the server answers', (tester, app) async {
    await start(tester, app, members: owners);

    await openBeach(tester);
    await tapVisible(tester, find.byKey(const ValueKey('household-mute')));

    expect(api.calls, contains('setMuted $beachHome true'));
    final stored = await tester.runAsync(
      () => app.app.store.watchHouseholds().first,
    );
    expect(
      stored!.firstWhere((h) => h.id == beachHome).notificationsMuted,
      isTrue,
    );
  });

  settingsTest('with no household left the home offers to create one', (
    tester,
    app,
  ) async {
    await start(tester, app, home: const HomeScreen());
    final l10n = await l10nFor(const Locale('en'));

    // As a sync that finds both gone would.
    unawaited(app.app.store.removeHousehold(pantryHome));
    unawaited(app.app.store.removeHousehold(beachHome));
    await settle(tester);

    expect(find.text(l10n.householdCreateFirst), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      settingsTest(
        'large text fits in ${locale.languageCode}, ${brightness.name}',
        (tester, app) async {
          await start(
            tester,
            app,
            members: owners,
            locale: locale,
            scale: 2,
            brightness: brightness,
          );
          api.invitationsOf[beachHome] = [
            InvitationInfo(
              id: 'i1',
              expiresAt: DateTime.utc(2026, 12, 14, 17, 30),
            ),
          ];
          final l10n = await l10nFor(locale);

          await openBeach(tester);
          expect(tester.takeException(), isNull);
          await tapVisible(
            tester,
            find.byKey(const ValueKey('household-delete')),
          );
          expect(find.text(l10n.householdDeleteQuestion), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tapVisible(tester, find.text(l10n.cancel).last);
          await tapVisible(tester, find.byType(BackButton));
          await openHome(tester);
          expect(tester.takeException(), isNull);
        },
      );

      settingsTest('the new household sheet fits large text in '
          '${locale.languageCode}, ${brightness.name}', (tester, app) async {
        await start(
          tester,
          app,
          locale: locale,
          scale: 2,
          brightness: brightness,
        );
        final l10n = await l10nFor(locale);

        await tapVisible(tester, find.byKey(const ValueKey('households-new')));
        expect(find.text(l10n.householdNewTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
        // An empty name is refused under the field.
        await tapVisible(
          tester,
          find.byKey(const ValueKey('household-create')),
        );
        expect(find.text(l10n.householdErrorName), findsOneWidget);
        expect(tester.takeException(), isNull);
        // Offline, the message joins the sheet.
        api.failure = const NetworkFailure();
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey('household-new-name')),
            matching: find.byType(EditableText),
          ),
          'Casa al mare',
        );
        await tapVisible(
          tester,
          find.byKey(const ValueKey('household-create')),
        );
        expect(find.text(l10n.householdOffline), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      settingsTest('the picker with no households fits large text in '
          '${locale.languageCode}, ${brightness.name}', (tester, app) async {
        await start(
          tester,
          app,
          households: const [],
          home: const HouseholdPickerScreen(),
          locale: locale,
          scale: 2,
          brightness: brightness,
        );
        final l10n = await l10nFor(locale);

        final create = find.byKey(const ValueKey('picker-new-household'));
        await tester.ensureVisible(create);
        await settle(tester);
        expect(find.text(l10n.householdCreateFirst), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tapVisible(tester, create);
        expect(find.text(l10n.householdNewTitle), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
