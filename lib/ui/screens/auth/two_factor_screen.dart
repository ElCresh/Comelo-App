import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../account/session.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/pinned_note.dart';
import 'auth_note.dart';

/// Asks for the code of the authenticator app, or a recovery code, and
/// repeats the sign-in with it.
class TwoFactorScreen extends ConsumerStatefulWidget {
  const TwoFactorScreen({
    super.key,
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  ConsumerState<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends ConsumerState<TwoFactorScreen> {
  final _code = TextEditingController();
  bool _recovery = false;
  bool _busy = false;
  String? _codeError;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _toggleRecovery() => setState(() {
    _recovery = !_recovery;
    _code.clear();
    _codeError = null;
    _error = null;
  });

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _codeError = null;
      _error = null;
    });
    final outcome = await ref
        .read(sessionProvider.notifier)
        .signIn(
          widget.email,
          widget.password,
          twoFactorCode: _code.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (outcome) {
        case SignInSucceeded():
          break;
        case InvalidTwoFactorCode():
        case TwoFactorRequired():
          _codeError = l10n.invalidTwoFactorCode;
        case InvalidCredentials():
          _error = l10n.invalidCredentials;
        case SignInOffline():
          _error = l10n.noConnection;
        case SignInRateLimited():
          _error = l10n.tooManyAttempts;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthNote(
      children: [
        NoteTitle(l10n.twoFactorTitle),
        NoteLead(l10n.twoFactorLead),
        NoteField(
          // A new field for each kind of code: keyboard and hints differ.
          key: ValueKey(_recovery),
          label: _recovery
              ? l10n.twoFactorRecoveryCodeLabel
              : l10n.twoFactorAppCodeLabel,
          controller: _code,
          placeholder: _recovery ? null : '123456',
          error: _codeError,
          keyboardType: _recovery ? TextInputType.text : TextInputType.number,
          textInputAction: TextInputAction.done,
          autofillHints: _recovery ? null : const [AutofillHints.oneTimeCode],
          onSubmitted: (_) => _submit(),
        ),
        if (_error case final error?) NoteError(error),
        ComeloRaisedButton(
          label: l10n.confirm,
          primary: true,
          onPressed: _busy ? null : _submit,
        ),
        NoteLink(
          _recovery ? l10n.useAppCode : l10n.useRecoveryCode,
          onTap: _busy ? null : _toggleRecovery,
        ),
      ],
    );
  }
}
