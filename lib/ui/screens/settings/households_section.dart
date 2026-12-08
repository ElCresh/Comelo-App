import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../account/household_actions.dart';
import '../../../data/account_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../pantry/pantry_view.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/paper_sheet.dart';
import '../../widgets/pinned_note.dart';
import 'household_screen.dart';
import 'settings_page.dart';

/// Small turns, repeated, so the labels look stuck on by hand.
const _tilts = [-0.008, 0.006, -0.004, 0.009];

/// The households of the person, each on a label that opens it, and the
/// way to create a new one.
class HouseholdsSection extends ConsumerWidget {
  const HouseholdsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final households = ref.watch(householdsProvider).valueOrNull ?? const [];
    final active = ref.watch(activeHouseholdProvider).valueOrNull;
    return SettingsPage(
      title: l10n.settingsHouseholds,
      children: [
        SettingsSection(
          heading: l10n.householdsYours,
          first: true,
          children: [
            SettingsLead(
              households.isEmpty ? l10n.householdsNone : l10n.householdsLead,
            ),
            for (final (i, household) in households.indexed)
              _HouseholdTag(
                household: household,
                inUse: household.id == active?.id,
                tilt: _tilts[i % _tilts.length],
                onTap: () => pushSettingsPage(
                  context,
                  HouseholdScreen(householdId: household.id),
                ),
              ),
            const SizedBox(height: 2),
            ComeloRaisedButton(
              key: const ValueKey('households-new'),
              label: l10n.householdsNew,
              onPressed: () => showCreateHouseholdSheet(context),
            ),
            SettingsLead(l10n.householdsJoinHint, size: 13),
          ],
        ),
      ],
    );
  }
}

/// "Owner · 3 members", for [household].
String householdSummary(AppLocalizations l10n, HouseholdInfo household) =>
    l10n.householdSummary(
      household.role == 'owner'
          ? l10n.householdRoleOwner
          : l10n.householdRoleMember,
      l10n.householdMemberCount(household.memberCount),
    );

/// A household on a paper label: its name by hand, the role of the person
/// and the members; the one in use carries a post-it.
class _HouseholdTag extends StatelessWidget {
  const _HouseholdTag({
    required this.household,
    required this.inUse,
    required this.tilt,
    required this.onTap,
  });

  final HouseholdInfo household;
  final bool inUse;
  final double tilt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final postit = Transform.rotate(
      angle: 0.05,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: const BoxDecoration(
          color: ComeloColors.postit,
          boxShadow: [
            BoxShadow(
              color: Color(0x40000000),
              offset: Offset(1, 2),
              blurRadius: 2,
            ),
          ],
        ),
        child: Text(
          l10n.householdInUse,
          style: handStyle(color: palette.ink, size: 16),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: inUse,
      child: GestureDetector(
        key: ValueKey('household-${household.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Transform.rotate(
          angle: tilt,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            decoration: BoxDecoration(
              color: palette.label,
              borderRadius: BorderRadius.circular(ComeloRadii.label),
              border: Border.all(color: palette.labelBorder),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40000000),
                  offset: Offset(1, 2),
                  blurRadius: 3,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        household.name,
                        style: handStyle(color: palette.ink, size: 24),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        householdSummary(l10n, household),
                        style: bodyStyle(color: palette.inkMuted, size: 13),
                      ),
                      if (inUse && largeText(context)) ...[
                        const SizedBox(height: 6),
                        postit,
                      ],
                    ],
                  ),
                ),
                if (inUse && !largeText(context)) ...[
                  postit,
                  const SizedBox(width: 6),
                ],
                Icon(Icons.chevron_right, size: 22, color: palette.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The message of [outcome] when it did not go through, from the ARB files;
/// null when it did.
String? householdOutcomeText(
  AppLocalizations l10n,
  HouseholdOutcome? outcome,
) => switch (outcome) {
  null || HouseholdDone() => null,
  HouseholdOffline() => l10n.householdOffline,
  HouseholdFailed() => l10n.householdFailed,
  HouseholdRefused(:final arbKey) => householdRefusalText(l10n, arbKey),
};

/// The message of a refusal from its ARB [key].
String householdRefusalText(AppLocalizations l10n, String key) => switch (key) {
  'householdLastMember' => l10n.householdLastMember,
  'householdNotMember' => l10n.householdNotMember,
  'householdForbidden' => l10n.householdForbidden,
  'householdErrorName' => l10n.householdErrorName,
  'householdInvitationGone' => l10n.householdInvitationGone,
  'householdMemberGone' => l10n.householdMemberGone,
  'householdNoLongerOwner' => l10n.householdNoLongerOwner,
  'inviteAlreadyMember' => l10n.inviteAlreadyMember,
  _ => l10n.householdFailed,
};

/// Asks the name of a new household and creates it; answers whether it
/// was created.
Future<bool> showCreateHouseholdSheet(BuildContext context) async {
  final created = await showPaperSheet<bool>(
    context,
    (context) => const CreateHouseholdSheet(),
  );
  return created ?? false;
}

class CreateHouseholdSheet extends ConsumerStatefulWidget {
  const CreateHouseholdSheet({super.key});

  @override
  ConsumerState<CreateHouseholdSheet> createState() =>
      _CreateHouseholdSheetState();
}

class _CreateHouseholdSheetState extends ConsumerState<CreateHouseholdSheet> {
  final _name = TextEditingController();
  HouseholdOutcome? _outcome;
  bool _creating = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _outcome = const HouseholdRefused('householdErrorName'));
      return;
    }
    setState(() {
      _creating = true;
      _outcome = null;
    });
    HouseholdOutcome outcome = const HouseholdFailed();
    try {
      outcome = await ref.read(householdActionsProvider).create(name);
    } finally {
      if (mounted) {
        setState(() {
          _creating = false;
          _outcome = outcome;
        });
      }
    }
    if (mounted && outcome is HouseholdDone) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final outcome = _outcome;
    final nameRefused =
        outcome is HouseholdRefused && outcome.arbKey == 'householdErrorName';
    final other = nameRefused ? null : householdOutcomeText(l10n, outcome);
    final navigator = Navigator.of(context);
    return PaperSheet(
      children: [
        SheetTitle(l10n.householdNewTitle),
        const SizedBox(height: 14),
        NoteField(
          key: const ValueKey('household-new-name'),
          label: l10n.householdName,
          controller: _name,
          error: nameRefused ? l10n.householdErrorName : null,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _creating ? null : _create(),
        ),
        if (other != null) ...[const SizedBox(height: 10), NoteError(other)],
        const SizedBox(height: 18),
        SheetPair(
          first: ComeloRaisedButton(
            label: l10n.cancel,
            onPressed: () => navigator.pop(false),
          ),
          second: ComeloRaisedButton(
            key: const ValueKey('household-create'),
            label: l10n.householdCreate,
            primary: true,
            onPressed: _creating ? null : _create,
          ),
        ),
      ],
    );
  }
}
