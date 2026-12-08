import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../account/session.dart';
import '../../../account/settings_actions.dart';
import '../../../config/server.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/paper_sheet.dart';
import '../../widgets/pinned_note.dart';
import '../auth/auth_note.dart';
import 'settings_page.dart';

/// The name and the email of the account, and the way to delete it, which
/// is done on the website.
class AccountSection extends ConsumerStatefulWidget {
  const AccountSection({super.key});

  @override
  ConsumerState<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends ConsumerState<AccountSection> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  SettingsOutcome? _outcome;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider);
    final account = session is SignedInState ? session.account : null;
    _name = TextEditingController(text: account?.name ?? '');
    _email = TextEditingController(text: account?.email ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _outcome = null;
    });
    SettingsOutcome outcome = const SettingsFailed();
    try {
      outcome = await ref
          .read(settingsActionsProvider)
          .saveAccount(_name.text.trim(), _email.text.trim());
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _outcome = outcome;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final save = ComeloRaisedButton(
      label: l10n.save,
      primary: true,
      onPressed: _saving ? null : _save,
    );
    final other = otherFieldsError(l10n, _outcome, const {'name', 'email'});
    return SettingsPage(
      title: l10n.settingsAccount,
      children: [
        SettingsSection(
          heading: l10n.settingsProfile,
          first: true,
          children: [
            NoteField(
              key: const ValueKey('settings-name'),
              label: l10n.nameLabel,
              controller: _name,
              error: fieldError(l10n, _outcome, 'name'),
              autofillHints: const [AutofillHints.name],
            ),
            NoteField(
              key: const ValueKey('settings-email'),
              label: l10n.settingsEmail,
              controller: _email,
              error: fieldError(l10n, _outcome, 'email'),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              onSubmitted: (_) => _saving ? null : _save(),
            ),
            if (largeText(context))
              save
            else
              Align(
                alignment: Alignment.centerRight,
                child: IntrinsicWidth(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 96),
                    child: save,
                  ),
                ),
              ),
            ?(other == null ? null : NoteError(other)),
            SettingsOutcomeNote(_outcome),
          ],
        ),
        SettingsSection(
          heading: l10n.settingsPrivacy,
          children: [
            SettingsLead(l10n.settingsPrivacyLead),
            ComeloRaisedButton(
              label: l10n.settingsPrivacyPolicy,
              trailingIcon: Icons.open_in_new,
              onPressed: () => openOutside(context, ref, privacyUrl),
            ),
          ],
        ),
        SettingsSection(
          heading: l10n.settingsDeleteAccount,
          children: [
            SettingsLead(l10n.settingsDeleteAccountLead),
            ComeloRaisedButton(
              label: l10n.settingsDeleteAccount,
              danger: true,
              trailingIcon: Icons.open_in_new,
              onPressed: () => openOutside(context, ref, accountDeletionUrl),
            ),
          ],
        ),
      ],
    );
  }
}
