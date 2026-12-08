import 'dart:async';

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account/session.dart';
import 'invite/invite_links.dart';
import 'l10n/app_localizations.dart';
import 'pantry/pantry_view.dart';
import 'providers.dart';
import 'ui/screens/auth/welcome_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/invite_screen.dart';
import 'ui/theme/comelo_theme.dart';
import 'ui/widgets/textured_surface.dart';

final _navigator = GlobalKey<NavigatorState>();

/// The app: the screen at the bottom of the stack follows the session, the
/// light and the language follow the settings of the account (the system's
/// until the settings are stored, and while nobody is signed in). An
/// invitation waiting is shown on top, once the session is known.
class ComeloApp extends ConsumerStatefulWidget {
  const ComeloApp({super.key});

  @override
  ConsumerState<ComeloApp> createState() => _ComeloAppState();
}

class _ComeloAppState extends ConsumerState<ComeloApp> {
  /// The page of the invitation, while it is in the stack.
  Route<void>? _invite;

  @override
  void initState() {
    super.initState();
    // An invitation that came before the app was drawn.
    scheduleMicrotask(_showInvite);
  }

  /// Pushes the page of the waiting invitation, unless it is shown already
  /// or the stored session is still being read.
  void _showInvite() {
    if (!mounted) return;
    if (ref.read(pendingInviteProvider) == null) return;
    if (ref.read(sessionProvider) is SessionLoading) return;
    if (_invite?.isActive ?? false) return;
    final navigator = _navigator.currentState;
    if (navigator == null) return;
    final route = MaterialPageRoute<void>(builder: (_) => const InviteScreen());
    _invite = route;
    unawaited(navigator.push(route));
  }

  @override
  Widget build(BuildContext context) {
    // Signing in or out drops the screens pushed on top of the old one; an
    // invitation still waiting comes back on top of the new one.
    ref.listen<SessionState>(sessionProvider, (previous, next) {
      if (previous.runtimeType != next.runtimeType) {
        // Signed out, or the session expired: an invitation opened by that
        // person is not shown to whoever comes next.
        if (previous is SignedInState && next is SignedOutState) {
          ref.read(pendingInviteProvider.notifier).clear();
        }
        _navigator.currentState?.popUntil((route) => route.isFirst);
        scheduleMicrotask(_showInvite);
      }
    });
    ref.listen<String?>(pendingInviteProvider, (_, token) {
      if (token != null) scheduleMicrotask(_showInvite);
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
