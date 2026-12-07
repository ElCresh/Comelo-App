import 'package:comelo/account/session.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/app.dart';
import 'package:comelo/data/account_models.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/ui/screens/auth/sign_in_screen.dart';
import 'package:comelo/ui/screens/auth/welcome_screen.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_session.dart';

const _account = AccountInfo(userId: 1, name: 'Andrea', email: 'a@b.it');

void main() {
  Future<FakeSession> start(WidgetTester tester, SessionState state) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final session = FakeSession(state);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(() => session),
          instanceProvider.overrideWith(
            (ref) async => const InstanceInfo(
              registrationOpen: true,
              sourceUrl: 'https://example.org/src',
            ),
          ),
        ],
        child: const ComeloApp(),
      ),
    );
    await tester.pumpAndSettle();
    return session;
  }

  testWidgets('loading shows the waiting screen', (tester) async {
    await start(tester, const SessionLoading());
    expect(find.byType(LoadingScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('signed out shows the welcome screen', (tester) async {
    await start(tester, const SignedOutState());
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Your session has ended. Sign in again.'), findsNothing);
  });

  testWidgets('an expired session shows the notice', (tester) async {
    await start(tester, const SignedOutState(expired: true));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Your session has ended. Sign in again.'), findsOneWidget);
  });

  testWidgets('signed in shows the home screen', (tester) async {
    await start(tester, const SignedInState(_account));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('signing in from a pushed screen lands on home', (tester) async {
    final session = await start(tester, const SignedOutState());
    await tester.tap(find.widgetWithText(ComeloRaisedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);

    session.emit(const SignedInState(_account));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });
}
