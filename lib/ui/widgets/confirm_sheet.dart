import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/comelo_theme.dart';
import 'item_sheet.dart';
import 'paper_sheet.dart';

/// Asks on a sheet of paper before something that cannot be undone: a
/// button to cancel and a red one, [confirmLabel], to go on. Answers true
/// only when the red one is pressed.
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final confirmed = await showPaperSheet<bool>(
    context,
    (context) =>
        ConfirmSheet(title: title, body: body, confirmLabel: confirmLabel),
  );
  return confirmed ?? false;
}

class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({
    super.key,
    required this.title,
    required this.body,
    required this.confirmLabel,
  });

  final String title;
  final String body;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    return PaperSheet(
      children: [
        SheetTitle(title),
        const SizedBox(height: 8),
        Text(body, style: bodyStyle().copyWith(height: 1.4)),
        const SizedBox(height: 18),
        SheetPair(
          first: ComeloRaisedButton(
            label: l10n.cancel,
            onPressed: () => navigator.pop(false),
          ),
          second: ComeloRaisedButton(
            key: const ValueKey('confirm-sheet-confirm'),
            label: confirmLabel,
            danger: true,
            onPressed: () => navigator.pop(true),
          ),
        ),
      ],
    );
  }
}
