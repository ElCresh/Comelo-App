import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../account/session.dart';
import '../../../invite/invite_links.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/pinned_note.dart';
import 'auth_note.dart';
import 'sign_in_screen.dart';

/// Name, email and password for a new account.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.invitationToken});

  /// The invitation the account is created with: the person joins its
  /// household, also when registration is closed.
  final String? invitationToken;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  static const _shownFields = {'name', 'email', 'password'};

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  /// The messages for the fields on this screen the server refused.
  Map<String, String> _fieldErrors = const {};
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _busy = true;
      _fieldErrors = const {};
      _error = null;
    });
    final invitation = widget.invitationToken;
    final pending = ref.read(pendingInviteProvider.notifier);
    // Told before the session starts: the invitation is then used already.
    if (invitation != null) {
      pending.followUp = InviteFollowUp.joinedOnRegistration;
    }
    final outcome = await ref
        .read(sessionProvider.notifier)
        .register(
          _name.text.trim(),
          _email.text.trim(),
          _password.text,
          invitationToken: invitation,
        );
    if (!mounted) return;
    if (invitation != null && outcome is! Registered) {
      pending.followUp = InviteFollowUp.acceptOnSignIn;
    }
    setState(() {
      _busy = false;
      switch (outcome) {
        case Registered():
          break;
        case RegisterInvalid(:final fields):
          _fieldErrors = {
            if (fields.contains('name')) 'name': l10n.registerNameInvalid,
            if (fields.contains('email')) 'email': l10n.registerEmailInvalid,
            if (fields.contains('password'))
              'password': l10n.registerPasswordInvalid,
          };
          // A field this screen does not show: a message that stands alone.
          if (fields.contains('invitation_token')) {
            _error = l10n.inviteInvalid;
          } else if (fields.any((f) => !_shownFields.contains(f))) {
            _error = l10n.registerInvalid;
          }
        case RegistrationClosed():
          _error = l10n.registrationClosed;
        case RegisterOffline():
          _error = l10n.noConnection;
        case RegisterRateLimited():
          _error = l10n.tooManyAttempts;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AutofillGroup(
      child: AuthNote(
        children: [
          NoteTitle(l10n.createAccount),
          NoteLead(l10n.registerLead),
          NoteField(
            label: l10n.nameLabel,
            controller: _name,
            error: _fieldErrors['name'],
            keyboardType: TextInputType.name,
            autofillHints: const [AutofillHints.name],
          ),
          NoteField(
            label: l10n.emailLabel,
            controller: _email,
            error: _fieldErrors['email'],
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          NoteField(
            label: l10n.passwordLabel,
            controller: _password,
            error: _fieldErrors['password'],
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            onSubmitted: (_) => _submit(),
          ),
          if (_error case final error?) NoteError(error),
          ComeloRaisedButton(
            label: l10n.createAccount,
            primary: true,
            onPressed: _busy ? null : _submit,
          ),
          NoteLink(
            l10n.haveAccountSignIn,
            onTap: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
