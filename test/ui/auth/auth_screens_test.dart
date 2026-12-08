import 'dart:async';

import 'package:comelo/account/session.dart';
import 'package:comelo/api/account_api.dart';
import 'package:comelo/config/server.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/ui/screens/auth/register_screen.dart';
import 'package:comelo/ui/screens/auth/sign_in_screen.dart';
import 'package:comelo/ui/screens/auth/two_factor_screen.dart';
import 'package:comelo/ui/screens/auth/welcome_screen.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/note_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_session.dart';
import '../../support/test_credentials.dart';

const _source = 'https://example.org/comelo-server';
const _open = InstanceInfo(registrationOpen: true, sourceUrl: _source);
const _closed = InstanceInfo(registrationOpen: false, sourceUrl: _source);

void main() {
  late FakeSession session;
  late List<Uri> opened;

  setUp(() {
    session = FakeSession();
    opened = [];
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// [instance] null keeps the instance loading; an [Exception] fails it;
  /// a function answers each fetch.
  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    Object? instance = _open,
    Locale locale = const Locale('it'),
    double scale = 1,
    bool evening = false,
    UrlOpener? opener,
    bool testLab = false,
  }) async {
    phone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(() => session),
          testLabProvider.overrideWith((ref) => testLab),
          instanceProvider.overrideWith(
            (ref) => switch (instance) {
              null => Completer<InstanceInfo>().future,
              InstanceInfo info => Future.value(info),
              Future<InstanceInfo> Function() fetch => fetch(),
              _ => Future<InstanceInfo>.error(instance),
            },
          ),
          openUrlProvider.overrideWithValue(
            opener ??
                (uri) async {
                  opened.add(uri);
                  return true;
                },
          ),
        ],
        child: MaterialApp(
          theme: comeloTheme(evening ? Brightness.dark : Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              padding: const EdgeInsets.only(top: 24, bottom: 16),
            ),
            child: child!,
          ),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(NoteField, label);

  Finder input(String label) =>
      find.descendant(of: field(label), matching: find.byType(TextField));

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(input(label)).controller!.text;

  Finder button(String label) => find.widgetWithText(ComeloRaisedButton, label);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('welcome', () {
    testWidgets('a pre-launch test device only signs in', (tester) async {
      await show(tester, const WelcomeScreen(), testLab: true);

      expect(button('Accedi'), findsOneWidget);
      expect(button('Crea account'), findsNothing);
    });

    testWidgets('offers to create an account when registration is open', (
      tester,
    ) async {
      await show(tester, const WelcomeScreen());

      expect(find.text('Comelo'), findsOneWidget);
      expect(
        find.text('La dispensa e le scadenze, sotto controllo.'),
        findsOneWidget,
      );
      expect(button('Accedi'), findsOneWidget);
      expect(button('Crea account'), findsOneWidget);
      expect(
        find.text('Su questo server le registrazioni sono chiuse.'),
        findsNothing,
      );
    });

    testWidgets('no "Crea account" when registration is closed', (
      tester,
    ) async {
      await show(tester, const WelcomeScreen(), instance: _closed);

      expect(button('Accedi'), findsOneWidget);
      expect(button('Crea account'), findsNothing);
      expect(
        find.text('Su questo server le registrazioni sono chiuse.'),
        findsOneWidget,
      );
    });

    testWidgets('only "Accedi" while the instance is loading', (tester) async {
      await show(tester, const WelcomeScreen(), instance: null);
      expect(button('Accedi'), findsOneWidget);
      expect(button('Crea account'), findsNothing);
    });

    testWidgets('only "Accedi" when the instance cannot be read', (
      tester,
    ) async {
      await show(tester, const WelcomeScreen(), instance: Exception('offline'));
      expect(button('Accedi'), findsOneWidget);
      expect(button('Crea account'), findsNothing);
      expect(
        find.text('Su questo server le registrazioni sono chiuse.'),
        findsNothing,
      );
    });

    group('after a failed instance request', () {
      late int fetches;
      Future<InstanceInfo> failOnce() async {
        fetches++;
        if (fetches == 1) throw Exception('offline');
        return _open;
      }

      setUp(() => fetches = 0);

      testWidgets('offers to try again', (tester) async {
        await show(tester, const WelcomeScreen(), instance: failOnce);
        expect(find.text('Impossibile raggiungere il server.'), findsOneWidget);
        expect(button('Crea account'), findsNothing);

        await tapText(tester, 'Riprova');
        expect(fetches, 2);
        expect(button('Crea account'), findsOneWidget);
        expect(find.text('Impossibile raggiungere il server.'), findsNothing);
      });

      testWidgets('tries again when the app comes back', (tester) async {
        await show(tester, const WelcomeScreen(), instance: failOnce);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();

        expect(fetches, 2);
        expect(button('Crea account'), findsOneWidget);
      });

      testWidgets('tries again when the welcome is shown again', (
        tester,
      ) async {
        await show(tester, const WelcomeScreen(), instance: failOnce);
        await tester.tap(button('Accedi'));
        await tester.pumpAndSettle();
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();

        expect(fetches, 2);
        expect(button('Crea account'), findsOneWidget);
      });

      testWidgets('a successful answer is kept', (tester) async {
        await show(tester, const WelcomeScreen());
        var reads = 0;
        // A resume does not fetch again when the instance is known.
        final container = ProviderScope.containerOf(
          tester.element(find.byType(WelcomeScreen)),
        );
        container.listen(instanceProvider, (_, _) => reads++);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(reads, 0);
        expect(button('Crea account'), findsOneWidget);
      });
    });

    testWidgets('the buttons open sign in and register', (tester) async {
      await show(tester, const WelcomeScreen());

      await tester.tap(button('Accedi'));
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);

      // No back button on the note: the system back gesture pops.
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);
    });

    testWidgets('the source code link opens the source of the server', (
      tester,
    ) async {
      await show(tester, const WelcomeScreen());
      await tapText(tester, 'Codice sorgente');
      expect(opened, [Uri.parse(_source)]);
    });

    testWidgets('without the instance the link opens the app source', (
      tester,
    ) async {
      await show(tester, const SignInScreen(), instance: Exception('offline'));
      await tapText(tester, 'Codice sorgente');
      expect(opened, [Uri.parse(comeloAppSource)]);
    });
  });

  group('links', () {
    for (final source in [
      'javascript:alert(1)',
      'file:///etc/passwd',
      'intent://scan/#Intent;scheme=zxing;end',
      'not a url',
    ]) {
      testWidgets('a source not on http or https opens the app source: '
          '$source', (tester) async {
        await show(
          tester,
          const WelcomeScreen(),
          instance: InstanceInfo(registrationOpen: true, sourceUrl: source),
        );
        await tapText(tester, 'Codice sorgente');
        expect(opened, [Uri.parse(comeloAppSource)]);
      });
    }

    testWidgets('a link that cannot be opened says so', (tester) async {
      await show(tester, const WelcomeScreen(), opener: (_) async => false);
      await tapText(tester, 'Codice sorgente');
      expect(find.text('Impossibile aprire la pagina.'), findsOneWidget);
    });

    testWidgets('a link whose opening fails says so', (tester) async {
      await show(
        tester,
        const SignInScreen(),
        opener: (_) async =>
            throw PlatformException(code: 'ACTIVITY_NOT_FOUND'),
      );
      await tapText(tester, 'Password dimenticata?');
      expect(find.text('Impossibile aprire la pagina.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('sign in', () {
    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(input('Indirizzo email'), 'andrea@esempio.it');
      await tester.enterText(input('Password'), kTestPassword);
    }

    testWidgets('labelled fields, sent from the keyboard', (tester) async {
      await show(tester, const SignInScreen());

      expect(find.text('Accedi'), findsNWidgets(2)); // title and button
      expect(
        find.text('Inserisci la tua email e la password.'),
        findsOneWidget,
      );
      expect(field('Indirizzo email'), findsOneWidget);
      expect(field('Password'), findsOneWidget);
      expect(tester.widget<TextField>(input('Password')).obscureText, isTrue);

      await fill(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(session.signInCalls, [
        (email: 'andrea@esempio.it', password: kTestPassword, code: null),
      ]);
    });

    testWidgets('wrong credentials: the error is under the password', (
      tester,
    ) async {
      session.onSignIn = (_) async => const InvalidCredentials();
      await show(tester, const SignInScreen());
      await fill(tester);
      await tester.tap(button('Accedi'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: field('Password'),
          matching: find.text('Email o password non corretti'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('two-factor opens the code screen', (tester) async {
      session.onSignIn = (_) async => const TwoFactorRequired();
      await show(tester, const SignInScreen());
      await fill(tester);
      await tester.tap(button('Accedi'));
      await tester.pumpAndSettle();

      expect(find.byType(TwoFactorScreen), findsOneWidget);
      expect(find.text('Codice di accesso'), findsOneWidget);
    });

    testWidgets('"Password dimenticata?" opens the web page', (tester) async {
      await show(tester, const SignInScreen());
      await tapText(tester, 'Password dimenticata?');
      expect(opened, [webPage('/forgot-password')]);
    });

    testWidgets('offline: message, fields kept', (tester) async {
      session.onSignIn = (_) async => const SignInOffline();
      await show(tester, const SignInScreen());
      await fill(tester);
      await tester.tap(button('Accedi'));
      await tester.pumpAndSettle();

      expect(find.text('Nessuna connessione. Riprova.'), findsOneWidget);
      expect(textOf(tester, 'Indirizzo email'), 'andrea@esempio.it');
      expect(textOf(tester, 'Password'), kTestPassword);
    });

    testWidgets('too many attempts', (tester) async {
      session.onSignIn = (_) async => const SignInRateLimited();
      await show(tester, const SignInScreen());
      await fill(tester);
      await tester.tap(button('Accedi'));
      await tester.pumpAndSettle();

      expect(find.text('Troppi tentativi, riprova tra poco.'), findsOneWidget);
    });
  });

  group('two-factor code', () {
    const screen = TwoFactorScreen(
      email: 'andrea@esempio.it',
      password: kTestPassword,
    );
    const appCode = "Codice dell'app di autenticazione";

    testWidgets('sends the code with the credentials', (tester) async {
      await show(tester, screen);
      expect(
        find.text(
          'Inserisci il codice mostrato dalla tua app di autenticazione.',
        ),
        findsOneWidget,
      );
      await tester.enterText(input(appCode), '123456');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(session.signInCalls, [
        (email: 'andrea@esempio.it', password: kTestPassword, code: '123456'),
      ]);
    });

    testWidgets('a wrong code shows the error', (tester) async {
      session.onSignIn = (_) async => const InvalidTwoFactorCode();
      await show(tester, screen);
      await tester.enterText(input(appCode), '000000');
      await tester.tap(button('Conferma'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: field(appCode),
          matching: find.text('Codice non corretto'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the button stays disabled while sending', (tester) async {
      final answer = Completer<SignInOutcome>();
      session.onSignIn = (_) => answer.future;
      await show(tester, screen);
      await tester.enterText(input(appCode), '123456');
      await tester.tap(button('Conferma'));
      await tester.pump();

      expect(
        tester.widget<ComeloRaisedButton>(button('Conferma')).onPressed,
        isNull,
      );
      await tester.tap(button('Conferma'));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(session.signInCalls, hasLength(1));

      answer.complete(const InvalidTwoFactorCode());
      await tester.pumpAndSettle();
      expect(
        tester.widget<ComeloRaisedButton>(button('Conferma')).onPressed,
        isNotNull,
      );
    });

    testWidgets('a recovery code can be used instead', (tester) async {
      await show(tester, screen);
      await tapText(tester, 'Usa un codice di recupero');

      expect(field('Codice di recupero'), findsOneWidget);
      expect(find.text("Usa il codice dell'app"), findsOneWidget);
      await tester.enterText(input('Codice di recupero'), 'abcde-fghij');
      await tester.tap(button('Conferma'));
      await tester.pumpAndSettle();
      expect(session.signInCalls.single.code, 'abcde-fghij');

      await tapText(tester, "Usa il codice dell'app");
      expect(field(appCode), findsOneWidget);
    });

    testWidgets('offline: message, code kept', (tester) async {
      session.onSignIn = (_) async => const SignInOffline();
      await show(tester, screen);
      await tester.enterText(input(appCode), '123456');
      await tester.tap(button('Conferma'));
      await tester.pumpAndSettle();

      expect(find.text('Nessuna connessione. Riprova.'), findsOneWidget);
      expect(textOf(tester, appCode), '123456');
    });
  });

  group('register', () {
    Future<void> fill(WidgetTester tester) async {
      await tester.enterText(input('Nome'), 'Andrea');
      await tester.enterText(input('Indirizzo email'), 'andrea@esempio.it');
      await tester.enterText(input('Password'), kTestPassword);
    }

    testWidgets('labelled fields, sent from the keyboard', (tester) async {
      await show(tester, const RegisterScreen());
      expect(
        find.text('Inserisci i tuoi dati per creare un account.'),
        findsOneWidget,
      );
      await fill(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(session.registerCalls, [
        (
          name: 'Andrea',
          email: 'andrea@esempio.it',
          password: kTestPassword,
          invitationToken: null,
        ),
      ]);
    });

    testWidgets('the error of a field goes under it, in the app language', (
      tester,
    ) async {
      session.onRegister = (_) async =>
          const RegisterInvalid({'email', 'password'});
      await show(tester, const RegisterScreen());
      await fill(tester);
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('it'));
      expect(
        find.descendant(
          of: field('Indirizzo email'),
          matching: find.text(l10n.registerEmailInvalid),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: field('Password'),
          matching: find.text(l10n.registerPasswordInvalid),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: field('Nome'),
          matching: find.text(l10n.registerNameInvalid),
        ),
        findsNothing,
      );
    });

    testWidgets('a name refused is told in the app language', (tester) async {
      session.onRegister = (_) async => const RegisterInvalid({'name'});
      await show(tester, const RegisterScreen());
      await fill(tester);
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('it'));
      expect(find.text(l10n.registerNameInvalid), findsOneWidget);
    });

    testWidgets('a field this screen does not show: a generic message', (
      tester,
    ) async {
      session.onRegister = (_) async => const RegisterInvalid({'device_name'});
      await show(tester, const RegisterScreen());
      await fill(tester);
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('it'));
      expect(find.text(l10n.registerInvalid), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NoteField),
          matching: find.text(l10n.registerInvalid),
        ),
        findsNothing,
      );
    });

    testWidgets('an invitation refused says so, not the generic message', (
      tester,
    ) async {
      session.onRegister = (_) async =>
          const RegisterInvalid({'invitation_token'});
      await show(tester, const RegisterScreen(invitationToken: 'abc'));
      await fill(tester);
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('it'));
      expect(find.text(l10n.inviteInvalid), findsOneWidget);
      expect(find.text(l10n.registerInvalid), findsNothing);
    });

    testWidgets('registration closed', (tester) async {
      session.onRegister = (_) async => const RegistrationClosed();
      await show(tester, const RegisterScreen());
      await fill(tester);
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();

      expect(
        find.text('Su questo server le registrazioni sono chiuse.'),
        findsOneWidget,
      );
    });

    testWidgets('offline: message, fields kept', (tester) async {
      session.onRegister = (_) async => const RegisterOffline();
      await show(tester, const RegisterScreen());
      await fill(tester);
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();

      expect(find.text('Nessuna connessione. Riprova.'), findsOneWidget);
      expect(textOf(tester, 'Nome'), 'Andrea');
      expect(textOf(tester, 'Indirizzo email'), 'andrea@esempio.it');
      expect(textOf(tester, 'Password'), kTestPassword);
    });

    testWidgets('429: too many attempts', (tester) async {
      session.onRegister = (_) async => const RegisterRateLimited();
      await show(tester, const RegisterScreen());
      await fill(tester);
      await tester.tap(button('Crea account'));
      await tester.pumpAndSettle();

      expect(find.text('Troppi tentativi, riprova tra poco.'), findsOneWidget);
    });

    testWidgets('"Hai già un account? Accedi" opens sign in', (tester) async {
      await show(tester, const RegisterScreen());
      await tapText(tester, 'Hai già un account? Accedi');
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });

  group('large text', () {
    for (final locale in const [Locale('en'), Locale('it')]) {
      testWidgets('welcome offline at 2x in ${locale.languageCode}', (
        tester,
      ) async {
        await show(
          tester,
          const WelcomeScreen(expired: true),
          instance: Exception('offline'),
          locale: locale,
          scale: 2,
        );
        expect(tester.takeException(), isNull);
      });
    }

    final screens = <String, Widget>{
      'welcome': const WelcomeScreen(expired: true),
      'sign in': const SignInScreen(),
      'two-factor': const TwoFactorScreen(email: 'a@b.it', password: 'x'),
      'register': const RegisterScreen(),
    };
    for (final locale in const [Locale('en'), Locale('it')]) {
      for (final evening in const [false, true]) {
        for (final MapEntry(key: name, value: screen) in screens.entries) {
          testWidgets('$name at 2x in ${locale.languageCode}, '
              '${evening ? 'evening' : 'day'} does not overflow', (
            tester,
          ) async {
            session.onSignIn = (_) async => const InvalidCredentials();
            session.onRegister = (_) async =>
                const RegisterInvalid({'name', 'email', 'password'});
            await show(
              tester,
              screen,
              locale: locale,
              scale: 2,
              evening: evening,
            );
            expect(tester.takeException(), isNull);

            // Errors under the fields make the note longer still.
            final submit = find.byType(ComeloRaisedButton).first;
            if (screen is SignInScreen) {
              await tester.ensureVisible(submit);
              await tester.tap(submit);
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
            if (screen is RegisterScreen) {
              for (final label in [
                locale.languageCode == 'it' ? 'Nome' : 'Name',
                locale.languageCode == 'it'
                    ? 'Indirizzo email'
                    : 'Email address',
                'Password',
              ]) {
                await tester.enterText(input(label), 'x');
              }
              final create = find.byType(ComeloRaisedButton).first;
              await tester.ensureVisible(create);
              await tester.tap(create);
              await tester.pumpAndSettle();
              expect(session.registerCalls, isNotEmpty);
              expect(tester.takeException(), isNull);
            }
          });
        }
      }
    }
  });
}
