import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../account/session.dart';
import '../../../config/server.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/pinned_note.dart';
import 'auth_note.dart';
import 'two_factor_screen.dart';

/// Email and password; asks for the two-factor code when the account has
/// one.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _passwordError;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final email = _email.text.trim();
    final password = _password.text;
    setState(() {
      _busy = true;
      _passwordError = null;
      _error = null;
    });
    final outcome = await ref
        .read(sessionProvider.notifier)
        .signIn(email, password);
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (outcome) {
        case SignInSucceeded():
        case TwoFactorRequired():
          break;
        case InvalidCredentials():
        case InvalidTwoFactorCode():
          _passwordError = l10n.invalidCredentials;
        case SignInOffline():
          _error = l10n.noConnection;
        case SignInRateLimited():
          _error = l10n.tooManyAttempts;
      }
    });
    if (outcome is TwoFactorRequired) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TwoFactorScreen(email: email, password: password),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AutofillGroup(
      child: AuthNote(
        children: [
          NoteTitle(l10n.signIn),
          NoteLead(l10n.signInLead),
          NoteField(
            label: l10n.emailLabel,
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          NoteField(
            label: l10n.passwordLabel,
            controller: _password,
            obscureText: true,
            error: _passwordError,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _submit(),
          ),
          if (_error case final error?) NoteError(error),
          ComeloRaisedButton(
            label: l10n.signIn,
            primary: true,
            onPressed: _busy ? null : _submit,
          ),
          NoteLink(
            l10n.forgotPassword,
            onTap: () => openOutside(context, ref, webPage('/forgot-password')),
          ),
        ],
      ),
    );
  }
}
