import 'dart:async';

import 'package:comelo/account/household_actions.dart';
import 'package:comelo/account/session.dart';
import 'package:comelo/account/token_store.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/app.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/data/database.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/invite/invite_links.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/notifications/notification_scheduler.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/auth/register_screen.dart';
import 'package:comelo/ui/screens/auth/sign_in_screen.dart';
import 'package:comelo/ui/screens/auth/welcome_screen.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/screens/invite_screen.dart';
import 'package:comelo/ui/screens/settings/households_section.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../../support/fake_session.dart';
import '../../support/household_api.dart';
import '../../support/pantry_app.dart';
import '../../support/test_credentials.dart';

const _token = 'Zk3vQ9tLw2XbN7cRfY4m';
const _link = 'https://comeloapp.com/invite/$_token';

/// The whole app over a database in memory, with the links of the system
/// replaced by [links].
class _InviteApp {
  late AppDatabase db;
  late PantryStore store;
  late FakeSession session;
  late FakeHouseholdApi api;
  late ProviderContainer container;
  final links = StreamController<Uri>.broadcast();
  late StreamSubscription<Uri> _links;

  Future<void> start(
    WidgetTester tester, {
    SessionState state = const SignedInState(pantryAccount),
    List<HouseholdInfo> households = const [homeHousehold],
    bool registrationOpen = true,
    Locale locale = const Locale('en'),
    Brightness brightness = Brightness.light,
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Followed while nobody is signed in.
    tester.platformDispatcher.localesTestValue = [locale];
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Followed while someone is.
    final settings = pantrySettings.copyWith(
      locale: locale.languageCode,
      appearance: brightness.name,
    );
    await tester.runAsync(() async {
      db = AppDatabase(NativeDatabase.memory());
      store = PantryStore(db);
      await store.claimFor(pantryAccount.userId);
      await store.saveAccount(pantryAccount, settings);
      await store.replaceHouseholds(households);
      await store.replaceServerState(pantryHome, SyncState(), 1);
    });
    final tokens = MemoryTokenStore();
    session = FakeSession(state);
    api = FakeHouseholdApi();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          sessionProvider.overrideWith(() => session),
          syncEngineProvider.overrideWithValue(SyncedEngine()),
          accountApiProvider.overrideWithValue(PantryAccountApi(settings)),
          householdApiProvider.overrideWithValue(api),
          instanceProvider.overrideWith(
            (ref) async => InstanceInfo(
              registrationOpen: registrationOpen,
              sourceUrl: 'https://example.org/src',
            ),
          ),
          tokenStoreProvider.overrideWithValue(tokens),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 7, 10)),
        ],
        child: const ComeloApp(),
      ),
    );
    container = ProviderScope.containerOf(
      tester.element(find.byType(ComeloApp)),
    );
    _links = listenToInviteLinks(container, links.stream);
    await settle(tester);
  }

  /// The invitation link opened on the phone.
  Future<void> open(WidgetTester tester) async {
    links.add(Uri.parse(_link));
    await settle(tester);
  }

  String? get pending => container.read(pendingInviteProvider);

  String? get activeId =>
      container.read(activeHouseholdProvider).valueOrNull?.id;

  Future<List<HouseholdInfo>> households(WidgetTester tester) async =>
      (await tester.runAsync(() => store.watchHouseholds().first))!;

  Future<void> stop(WidgetTester tester) async {
    unawaited(_links.cancel());
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await tester.runAsync(db.close);
  }
}

void _inviteTest(
  String description,
  Future<void> Function(WidgetTester tester, _InviteApp app) body,
) {
  testWidgets(description, (tester) async {
    final app = _InviteApp();
    await body(tester, app);
    await app.stop(tester);
  });
}

Future<AppLocalizations> _l10n(Locale locale) =>
    AppLocalizations.delegate.load(locale);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settle(tester);
}

Finder _button(String label) => find.widgetWithText(ComeloRaisedButton, label);

Finder _input(String label) => find.descendant(
  of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
  matching: find.byType(EditableText),
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);

  const en = Locale('en');

  _inviteTest('signed in, joining stores the household and shows it', (
    tester,
    app,
  ) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    expect(find.byType(HomeScreen), findsOneWidget);

    await app.open(tester);

    expect(find.byType(InviteScreen), findsOneWidget);
    expect(find.text(l10n.inviteFrom('Giulia', 'Beach house')), findsOneWidget);
    expect(app.api.calls, ['preview $_token']);

    await _tap(tester, _button(l10n.inviteJoin));

    expect(app.api.calls, ['preview $_token', 'accept $_token']);
    final stored = await app.households(tester);
    expect(stored.singleWhere((h) => h.id == beachHome).role, 'member');
    expect(app.activeId, beachHome);
    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  _inviteTest('already a member, the household of the name opens', (
    tester,
    app,
  ) async {
    await app.start(tester, households: const [homeHousehold, beachHousehold]);
    final l10n = await _l10n(en);
    app.api.failures['accept'] = const ServerFailure(409, 'already_member');
    unawaited(
      app.container.read(activeHouseholdProvider.notifier).choose(pantryHome),
    );
    await settle(tester);
    expect(app.activeId, pantryHome);

    await app.open(tester);
    await _tap(tester, _button(l10n.inviteJoin));

    expect(app.activeId, beachHome);
    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(find.text(l10n.householdFailed), findsNothing);
  });

  test('already a member has its own message in both languages', () async {
    for (final locale in const [Locale('en'), Locale('it')]) {
      final l10n = await _l10n(locale);
      expect(
        householdRefusalText(l10n, householdRefusalKey('already_member')!),
        l10n.inviteAlreadyMember,
      );
    }
    expect(
      (await _l10n(en)).inviteAlreadyMember,
      'You are already a member of this household.',
    );
    expect(
      (await _l10n(const Locale('it'))).inviteAlreadyMember,
      'Fai già parte di questa casa.',
    );
  });

  _inviteTest('already a member of no household here, it is told', (
    tester,
    app,
  ) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    app.api.failures['accept'] = const ServerFailure(409, 'already_member');

    await app.open(tester);
    await _tap(tester, _button(l10n.inviteJoin));

    expect(find.byType(InviteScreen), findsOneWidget);
    expect(find.text(l10n.inviteAlreadyMember), findsOneWidget);
    expect(find.text(l10n.householdFailed), findsNothing);
    expect(_button(l10n.inviteJoin), findsNothing);
    expect(app.activeId, pantryHome);

    await _tap(tester, _button(l10n.close));

    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(app.activeId, pantryHome);
  });

  _inviteTest('a notification tapped while joining keeps the invitation', (
    tester,
    app,
  ) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    await app.open(tester);
    final accepted = Completer<void>();
    app.api.gate = accepted;
    await _tap(tester, _button(l10n.inviteJoin));
    expect(app.api.calls, ['preview $_token', 'accept $_token']);

    app.container.read(notificationTapProvider.notifier).open(pantryHome);
    await settle(tester);
    expect(find.byType(InviteScreen), findsOneWidget);
    expect(app.container.read(notificationTapProvider), isNull);

    accepted.complete();
    await settle(tester);

    expect(app.api.calls, ['preview $_token', 'accept $_token']);
    expect(app.activeId, beachHome);
    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  _inviteTest('an unknown invitation is told, and closed', (tester, app) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    app.api.failures['preview'] = const NotFoundFailure();

    await app.open(tester);

    expect(find.text(l10n.inviteInvalid), findsOneWidget);
    expect(_button(l10n.inviteJoin), findsNothing);

    await _tap(tester, find.text(l10n.close));

    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(app.activeId, pantryHome);
  });

  _inviteTest('an expired invitation is told as well', (tester, app) async {
    await app.start(tester);
    final l10n = await _l10n(const Locale('it'));
    app.api.invitation = const InvitationPreview(
      householdName: 'Beach house',
      invitedBy: 'Giulia',
      valid: false,
    );

    await app.open(tester);

    expect(l10n.inviteInvalid, 'Questo invito è scaduto o non è più valido.');
    expect(find.text((await _l10n(en)).inviteInvalid), findsOneWidget);
    expect(_button((await _l10n(en)).inviteJoin), findsNothing);
  });

  _inviteTest('an invitation gone meanwhile is told when joining', (
    tester,
    app,
  ) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    app.api.failures['accept'] = const NotFoundFailure();

    await app.open(tester);
    await _tap(tester, _button(l10n.inviteJoin));

    expect(find.text(l10n.inviteInvalid), findsOneWidget);
    expect(app.activeId, pantryHome);
  });

  _inviteTest('signed out, the invitation is accepted after signing in', (
    tester,
    app,
  ) async {
    await app.start(tester, state: const SignedOutState());
    final l10n = await _l10n(en);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    app.session.onSignIn = (_) async {
      app.session.emit(const SignedInState(pantryAccount));
      return const SignInSucceeded();
    };

    await app.open(tester);

    expect(find.text(l10n.inviteFrom('Giulia', 'Beach house')), findsOneWidget);
    expect(_button(l10n.inviteJoin), findsNothing);
    expect(_button(l10n.createAccount), findsOneWidget);

    await _tap(tester, _button(l10n.signIn));
    expect(find.byType(SignInScreen), findsOneWidget);
    await tester.enterText(_input(l10n.emailLabel), 'a@b.it');
    await tester.enterText(_input(l10n.passwordLabel), kTestPassword);
    await _tap(tester, _button(l10n.signIn));

    expect(app.session.signInCalls, hasLength(1));
    expect(app.api.calls.last, 'accept $_token');
    expect(app.api.calls.where((c) => c.startsWith('accept')), hasLength(1));
    expect(app.activeId, beachHome);
    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(find.byType(SignInScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  for (final expired in [false, true]) {
    final how = expired ? 'the session expires' : 'the person signs out';
    _inviteTest('when $how, the invitation is forgotten', (tester, app) async {
      await app.start(tester);
      await app.open(tester);
      expect(find.byType(InviteScreen), findsOneWidget);
      app.container.read(pendingInviteProvider.notifier).followUp =
          InviteFollowUp.acceptOnSignIn;

      app.session.emit(SignedOutState(expired: expired));
      await settle(tester);

      expect(app.pending, isNull);
      expect(
        app.container.read(pendingInviteProvider.notifier).followUp,
        InviteFollowUp.none,
      );
      expect(find.byType(InviteScreen), findsNothing);
      expect(find.byType(WelcomeScreen), findsOneWidget);

      // Whoever signs in next is not asked to join.
      app.session.emit(const SignedInState(pantryAccount));
      await settle(tester);

      expect(find.byType(InviteScreen), findsNothing);
      expect(app.api.calls.where((c) => c.startsWith('accept')), isEmpty);
    });
  }

  _inviteTest('backing out of signing in, a later sign-in asks again', (
    tester,
    app,
  ) async {
    await app.start(tester, state: const SignedOutState());
    final l10n = await _l10n(en);

    await app.open(tester);
    await _tap(tester, _button(l10n.signIn));
    expect(find.byType(SignInScreen), findsOneWidget);
    // System back from the sign-in, then from the invitation.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(InviteScreen), findsOneWidget);
    expect(
      app.container.read(pendingInviteProvider.notifier).followUp,
      InviteFollowUp.none,
    );
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    // Signing in from the welcome screen.
    app.session.emit(const SignedInState(pantryAccount));
    await settle(tester);

    expect(app.api.calls.where((c) => c.startsWith('accept')), isEmpty);
    expect(find.byType(InviteScreen), findsOneWidget);
    expect(_button(l10n.inviteJoin), findsOneWidget);
    expect(app.activeId, pantryHome);
  });

  _inviteTest('signed out, closing keeps the welcome screen', (
    tester,
    app,
  ) async {
    await app.start(tester, state: const SignedOutState());
    final l10n = await _l10n(en);

    await app.open(tester);
    await _tap(tester, find.text(l10n.close));

    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  _inviteTest('an account created with the invitation sends its token', (
    tester,
    app,
  ) async {
    // What the server stores for the new account: its own household, and
    // the one of the invitation, joined as it was created.
    await app.start(
      tester,
      state: const SignedOutState(),
      registrationOpen: false,
      households: [
        homeHousehold,
        beachHousehold.copyWith(role: 'member'),
      ],
    );
    final l10n = await _l10n(en);
    app.session.onRegister = (_) async {
      app.session.emit(const SignedInState(pantryAccount));
      return const Registered();
    };

    await app.open(tester);
    // Registration is closed for everyone else, not for who is invited.
    await _tap(tester, _button(l10n.createAccount));
    expect(find.byType(RegisterScreen), findsOneWidget);
    await tester.enterText(_input(l10n.nameLabel), 'Carla');
    await tester.enterText(_input(l10n.emailLabel), 'carla@example.com');
    await tester.enterText(_input(l10n.passwordLabel), kTestPassword);
    await _tap(tester, _button(l10n.createAccount));

    expect(app.session.registerCalls.single.invitationToken, _token);
    // The registration used the invitation: it is not accepted again.
    expect(app.api.calls.where((c) => c.startsWith('accept')), isEmpty);
    expect(app.activeId, beachHome);
    expect(app.pending, isNull);
    expect(find.byType(InviteScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  _inviteTest('a refused registration keeps the invitation', (
    tester,
    app,
  ) async {
    await app.start(
      tester,
      state: const SignedOutState(),
      registrationOpen: false,
    );
    final l10n = await _l10n(en);
    app.session.onRegister = (_) async => const RegistrationClosed();

    await app.open(tester);
    await _tap(tester, _button(l10n.createAccount));
    await tester.enterText(_input(l10n.nameLabel), 'Carla');
    await tester.enterText(_input(l10n.emailLabel), 'carla@example.com');
    await tester.enterText(_input(l10n.passwordLabel), kTestPassword);
    await _tap(tester, _button(l10n.createAccount));

    expect(find.text(l10n.registrationClosed), findsOneWidget);
    expect(app.pending, _token);
    expect(
      app.container.read(pendingInviteProvider.notifier).followUp,
      InviteFollowUp.acceptOnSignIn,
    );
  });

  _inviteTest('offline, the invitation can be asked again', (
    tester,
    app,
  ) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    app.api.failures['preview'] = const NetworkFailure();

    await app.open(tester);

    expect(find.text(l10n.inviteOffline), findsOneWidget);
    expect(_button(l10n.inviteJoin), findsNothing);

    app.api.failures.remove('preview');
    await _tap(tester, find.text(l10n.retry));

    expect(find.text(l10n.inviteOffline), findsNothing);
    expect(_button(l10n.inviteJoin), findsOneWidget);
    expect(app.api.calls, ['preview $_token', 'preview $_token']);
  });

  _inviteTest('offline when joining, nothing changes', (tester, app) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    app.api.failures['accept'] = const NetworkFailure();

    await app.open(tester);
    await _tap(tester, _button(l10n.inviteJoin));

    expect(find.text(l10n.inviteOffline), findsOneWidget);
    expect(_button(l10n.inviteJoin), findsOneWidget);
    expect(app.activeId, pantryHome);
    expect(app.pending, _token);
  });

  _inviteTest('an invitation without its author names only the household', (
    tester,
    app,
  ) async {
    await app.start(tester);
    final l10n = await _l10n(en);
    app.api.invitation = const InvitationPreview(
      householdName: 'Beach house',
      invitedBy: null,
      valid: true,
    );

    await app.open(tester);

    expect(find.text(l10n.inviteToJoin('Beach house')), findsOneWidget);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      final where = '${locale.languageCode}, ${brightness.name}';

      _inviteTest('signed in, large text fits in $where', (tester, app) async {
        await app.start(
          tester,
          locale: locale,
          brightness: brightness,
          scale: 2,
        );
        final l10n = await _l10n(locale);
        app.api.failures['accept'] = const NetworkFailure();

        await app.open(tester);
        expect(_button(l10n.inviteJoin), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _tap(tester, _button(l10n.inviteJoin));
        expect(find.text(l10n.inviteOffline), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      _inviteTest('signed out, large text fits in $where', (tester, app) async {
        await app.start(
          tester,
          state: const SignedOutState(),
          locale: locale,
          brightness: brightness,
          scale: 2,
        );
        final l10n = await _l10n(locale);

        await app.open(tester);
        expect(_button(l10n.createAccount), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      _inviteTest('an invalid invitation fits large text in $where', (
        tester,
        app,
      ) async {
        await app.start(
          tester,
          locale: locale,
          brightness: brightness,
          scale: 2,
        );
        final l10n = await _l10n(locale);
        app.api.failures['preview'] = const NotFoundFailure();

        await app.open(tester);
        expect(find.text(l10n.inviteInvalid), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      _inviteTest('already a member fits large text in $where', (
        tester,
        app,
      ) async {
        await app.start(
          tester,
          locale: locale,
          brightness: brightness,
          scale: 2,
        );
        final l10n = await _l10n(locale);
        app.api.failures['accept'] = const ServerFailure(409, 'already_member');

        await app.open(tester);
        await _tap(tester, _button(l10n.inviteJoin));
        expect(find.text(l10n.inviteAlreadyMember), findsOneWidget);
        expect(_button(l10n.close), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      _inviteTest('offline fits large text in $where', (tester, app) async {
        await app.start(
          tester,
          locale: locale,
          brightness: brightness,
          scale: 2,
        );
        final l10n = await _l10n(locale);
        app.api.failures['preview'] = const NetworkFailure();

        await app.open(tester);
        expect(find.text(l10n.inviteOffline), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
