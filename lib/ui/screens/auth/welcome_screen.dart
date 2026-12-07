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
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key, this.expired = false});

  /// The server refused the stored session: ask to sign in again.
  final bool expired;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // Unknown while loading or offline: only signing in is offered.
    final registrationOpen = ref
        .watch(instanceProvider)
        .valueOrNull
        ?.registrationOpen;
    return AuthNote(
      centered: true,
      children: [
        const NoteTitle('Comelo', size: 40),
        NoteLead(l10n.welcomeTagline),
        if (expired) NoteError(l10n.sessionExpired),
        const SizedBox(height: 18),
        ComeloRaisedButton(
          label: l10n.signIn,
          primary: true,
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SignInScreen())),
        ),
        if (registrationOpen == true)
          ComeloRaisedButton(
            label: l10n.createAccount,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
            ),
          ),
        if (registrationOpen == false) NoteLead(l10n.registrationClosed),
      ],
    );
  }
}
