import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../../pantry/pantry_view.dart';
import '../widgets/household_label.dart';
import '../widgets/item_sheet.dart';
import '../widgets/pinned_note.dart';
import 'auth/auth_note.dart';
import 'settings/households_section.dart';

/// Small turns, repeated, so the labels look stuck on by hand.
const _tilts = [-0.008, 0.006, -0.004, 0.009];

/// The households of the person written on labels, the one in use on a
/// post-it; choosing one shows its pantry. A new household can be created
/// here too, which is the only way on when none is left.
class HouseholdPickerScreen extends ConsumerWidget {
  const HouseholdPickerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final households = ref.watch(householdsProvider).valueOrNull ?? const [];
    final active = ref.watch(activeHouseholdProvider).valueOrNull;
    return AuthNote(
      children: [
        NoteTitle(l10n.chooseHousehold, size: 28),
        NoteLead(
          households.isEmpty ? l10n.noHouseholdsLead : l10n.chooseHouseholdLead,
        ),
        const SizedBox(height: 4),
        for (final (i, household) in households.indexed)
          HouseholdLabel(
            name: household.name,
            activeText: l10n.householdInUse,
            tilt: _tilts[i % _tilts.length],
            active: household.id == active?.id,
            onTap: () {
              ref.read(activeHouseholdProvider.notifier).choose(household.id);
              Navigator.of(context).pop();
            },
          ),
        const SizedBox(height: 4),
        ComeloRaisedButton(
          key: const ValueKey('picker-new-household'),
          label: households.isEmpty
              ? l10n.householdCreateFirst
              : l10n.householdsNew,
          primary: households.isEmpty,
          onPressed: () async {
            final navigator = Navigator.of(context);
            final created = await showCreateHouseholdSheet(context);
            // With none before, the new one is the one shown.
            if (created && households.isEmpty) navigator.pop();
          },
        ),
      ],
    );
  }
}
