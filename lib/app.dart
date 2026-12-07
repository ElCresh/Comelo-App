import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account/session.dart';
import 'l10n/app_localizations.dart';
import 'pantry/pantry_view.dart';
import 'providers.dart';
import 'ui/screens/auth/welcome_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/theme/comelo_theme.dart';
import 'ui/widgets/textured_surface.dart';

final _navigator = GlobalKey<NavigatorState>();

/// The app: the screen at the bottom of the stack follows the session, the
/// light and the language follow the settings of the account (the system's
/// until the settings are stored, and while nobody is signed in).
class ComeloApp extends ConsumerWidget {
  const ComeloApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Signing in or out drops the screens pushed on top of the old one.
    ref.listen<SessionState>(sessionProvider, (previous, next) {
      if (previous.runtimeType != next.runtimeType) {
        _navigator.currentState?.popUntil((route) => route.isFirst);
      }
    });
    final session = ref.watch(sessionProvider);
    final settings = session is SignedInState
        ? ref.watch(settingsProvider).valueOrNull
        : null;
    final appearance = settings?.appearance;
    return MaterialApp(
      title: 'Comelo',
      navigatorKey: _navigator,
      theme: comeloTheme(Brightness.light),
      darkTheme: comeloTheme(Brightness.dark),
      themeMode: themeModeFor(appearance ?? 'system'),
      // The language of the account, once stored; the device's until then.
      locale: settings == null ? null : Locale(settings.locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // English first: it is the fallback for unsupported locales.
      supportedLocales: const [Locale('en'), Locale('it')],
      home: switch (session) {
        SessionLoading() => const LoadingScreen(),
        SignedOutState(:final expired) => WelcomeScreen(expired: expired),
        SignedInState() => const HomeScreen(),
      },
    );
  }
}

/// Shown while the stored session is read: only the wood of the shelf.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SizedBox.expand(
      child: TexturedSurface(
        texture: 'wood-dark',
        top: ComeloColors.woodDarkTop,
        bottom: ComeloColors.woodDarkBottom,
        tint: 0.42,
      ),
    ),
  );
}
