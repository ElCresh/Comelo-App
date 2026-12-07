import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/server.dart';
import '../../../l10n/app_localizations.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/item_sheet.dart';
import '../auth/auth_note.dart';
import 'settings_page.dart';

/// The password and two-factor authentication: both are changed on the
/// website, which opens in the browser.
class SecuritySection extends ConsumerWidget {
  const SecuritySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final muted = context.palette.inkMuted;
    void open() => openOutside(context, ref, securityUrl);
    return SettingsPage(
      title: l10n.settingsSecurity,
      children: [
        SettingsSection(
          heading: l10n.settingsPassword,
          first: true,
          children: [
            SettingsLead(l10n.settingsPasswordLead),
            ComeloRaisedButton(
              label: l10n.settingsChangePassword,
              trailingIcon: Icons.open_in_new,
              onPressed: open,
            ),
          ],
        ),
        SettingsSection(
          heading: l10n.settingsTwoFactor,
          children: [
            SettingsLead(l10n.settingsTwoFactorLead),
            ComeloRaisedButton(
              label: l10n.settingsTwoFactor,
              trailingIcon: Icons.open_in_new,
              onPressed: open,
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                Icons.info_outline,
                size: MediaQuery.textScalerOf(context).scale(18),
                color: muted,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: SettingsLead(
                l10n.settingsOpensInBrowser(securityUrl.host),
                size: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
