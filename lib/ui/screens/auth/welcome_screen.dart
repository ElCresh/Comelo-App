import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/pinned_note.dart';
import 'auth_note.dart';
import 'register_screen.dart';
import 'sign_in_screen.dart';

/// The first screen without a session: sign in, or create an account when
/// the server allows it.
///
/// What the server allows is asked again after a failed request: when the
/// app comes back to the foreground, when this screen is shown again and on
/// request.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key, this.expired = false});

  /// The server refused the stored session: ask to sign in again.
  final bool expired;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refetchIfFailed();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refetchIfFailed();
  }

  /// A known answer is kept; only a failed request is repeated.
  void _refetchIfFailed() {
    final instance = ref.read(instanceProvider);
    if (instance.hasError && !instance.isLoading) {
      ref.invalidate(instanceProvider);
    }
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) _refetchIfFailed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final instance = ref.watch(instanceProvider);
    // Unknown while loading or offline: only signing in is offered.
    final registrationOpen = instance.valueOrNull?.registrationOpen;
    final failed = instance.hasError && !instance.isLoading;
    // The robots of the pre-launch report sign in with the test account
    // given to Google instead of filling in the registration form.
    final testLab = ref.watch(testLabProvider).valueOrNull ?? true;
    return AuthNote(
      centered: true,
      children: [
        const NoteTitle('Comelo', size: 40),
        NoteLead(l10n.welcomeTagline),
        if (widget.expired) NoteError(l10n.sessionExpired),
        const SizedBox(height: 18),
        ComeloRaisedButton(
          label: l10n.signIn,
          primary: true,
          onPressed: () => _open(const SignInScreen()),
        ),
        if (registrationOpen == true && !testLab)
          ComeloRaisedButton(
            label: l10n.createAccount,
            onPressed: () => _open(const RegisterScreen()),
          ),
        if (registrationOpen == false) NoteLead(l10n.registrationClosed),
        if (failed) ...[
          NoteError(l10n.serverUnreachable),
          NoteLink(l10n.retry, onTap: _refetchIfFailed),
        ],
      ],
    );
  }
}
