import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../account/household_actions.dart';
import '../../../account/session.dart';
import '../../../data/account_models.dart';
import '../../../l10n/app_localizations.dart';
import '../../../pantry/pantry_view.dart';
import '../../../providers.dart';
import '../../format/numeric_dates.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/confirm_sheet.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/paper_sheet.dart';
import '../../widgets/pinned_note.dart';
import 'households_section.dart';
import 'settings_page.dart';

/// The parts of the page whose last change is told under them.
enum _Part { load, name, members, invitations, notifications, leave }

/// A household: its name, its members and invitations, the notifications
/// of the person and the way out. What only the owner may change is shown
/// only to the owner. Everything here needs a connection; when the
/// household goes away from the device the page closes.
class HouseholdScreen extends ConsumerStatefulWidget {
  const HouseholdScreen({super.key, required this.householdId});

  final String householdId;

  @override
  ConsumerState<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends ConsumerState<HouseholdScreen> {
  final _name = TextEditingController();
  HouseholdDetails? _details;
  bool _loading = false;
  bool _seen = false;
  bool _closing = false;
  bool _saved = false;

  /// What runs now; while something runs, nothing else can start.
  String? _busy;

  /// The last outcome of each part that did not go through.
  final _outcomes = <_Part, HouseholdOutcome>{};

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      householdsProvider,
      (_, next) => _households(next),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  HouseholdActions get _actions => ref.read(householdActionsProvider);

  HouseholdInfo? _find(List<HouseholdInfo>? households) =>
      households?.where((h) => h.id == widget.householdId).firstOrNull;

  HouseholdInfo? get _household =>
      _find(ref.read(householdsProvider).valueOrNull);

  void _households(AsyncValue<List<HouseholdInfo>> households) {
    final list = households.valueOrNull;
    if (list == null) return;
    final household = _find(list);
    if (household == null) {
      _close();
      return;
    }
    if (!_seen) {
      _seen = true;
      _name.text = household.name;
      scheduleMicrotask(_load);
    }
  }

  /// The household is no longer on the device (left, deleted, or the
  /// person was removed): the page goes, also when it is not on top.
  void _close() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isActive) {
        Navigator.of(context).removeRoute(route);
      }
    });
  }

  Future<void> _load() async {
    final household = _household;
    if (household == null || !mounted) return;
    setState(() {
      _loading = true;
      _outcomes.remove(_Part.load);
    });
    HouseholdOutcome outcome = const HouseholdFailed();
    try {
      outcome = await _actions.details(household);
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          if (outcome case HouseholdDone(:final details?)) {
            _details = details;
          } else {
            _outcomes[_Part.load] = outcome;
          }
        });
      }
    }
  }

  /// Runs [action] for [part], with every control off meanwhile, and keeps
  /// what it ended with. The members are read again after a change of
  /// them, done or not.
  Future<HouseholdOutcome> _run(
    _Part part,
    String busy,
    Future<HouseholdOutcome> Function(HouseholdInfo household) action, {
    bool reload = false,
  }) async {
    final household = _household;
    if (household == null || _busy != null) return const HouseholdFailed();
    setState(() {
      _busy = busy;
      _saved = false;
      _outcomes.remove(part);
    });
    HouseholdOutcome outcome = const HouseholdFailed();
    try {
      outcome = await action(household);
    } finally {
      if (mounted) {
        setState(() {
          _busy = null;
          if (outcome is HouseholdDone) {
            _saved = part == _Part.name;
          } else {
            _outcomes[part] = outcome;
          }
        });
      }
    }
    if (reload && mounted && outcome is! HouseholdOffline) {
      unawaited(_load());
    }
    return outcome;
  }

  Future<void> _rename() =>
      _run(_Part.name, 'name', (h) => _actions.rename(h, _name.text.trim()));

  Future<void> _setMuted(bool muted) =>
      _run(_Part.notifications, 'mute', (h) => _actions.setMuted(h, muted));

  Future<void> _invite(AppLocalizations l10n) async {
    final outcome = await _run(
      _Part.invitations,
      'invite',
      (h) => _actions.invite(h),
      reload: true,
    );
    final url = switch (outcome) {
      HouseholdDone(:final invitation?) => invitation.url,
      _ => null,
    };
    final household = _household;
    if (url == null || household == null) return;
    try {
      await ref.read(shareProvider)(
        l10n.householdInviteText(household.name, url),
      );
    } catch (e, stack) {
      developer.log(
        'The share sheet could not be opened (${e.runtimeType})',
        name: 'comelo.households',
        stackTrace: stack,
      );
    }
  }

  Future<void> _revoke(InvitationInfo invitation) => _run(
    _Part.invitations,
    'invitation-${invitation.id}',
    (h) => _actions.revokeInvitation(h, invitation.id),
    reload: true,
  );

  Future<void> _makeOwner(AppLocalizations l10n, MemberInfo member) async {
    final household = _household;
    if (household == null) return;
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.householdMakeOwnerQuestion,
      body: l10n.householdMakeOwnerBody(member.name, household.name),
      confirmLabel: l10n.householdMakeOwner,
    );
    if (!confirmed || !mounted) return;
    await _run(
      _Part.members,
      'member-${member.userId}',
      (h) => _actions.transferOwnership(h, member.userId),
      reload: true,
    );
  }

  Future<void> _remove(AppLocalizations l10n, MemberInfo member) async {
    final household = _household;
    if (household == null) return;
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.householdRemoveQuestion,
      body: l10n.householdRemoveBody(member.name, household.name),
      confirmLabel: l10n.householdRemove,
    );
    if (!confirmed || !mounted) return;
    await _run(
      _Part.members,
      'member-${member.userId}',
      (h) => _actions.removeMember(h, member.userId),
      reload: true,
    );
  }

  Future<void> _leave(AppLocalizations l10n, MemberInfo? nextOwner) async {
    final household = _household;
    if (household == null) return;
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.householdLeaveQuestion,
      body: nextOwner == null
          ? l10n.householdLeaveBody(household.name)
          : l10n.householdLeaveBodyOwner(household.name, nextOwner.name),
      confirmLabel: l10n.householdLeave,
    );
    if (!confirmed || !mounted) return;
    await _run(_Part.leave, 'leave', (h) => _actions.leave(h));
  }

  Future<void> _delete(AppLocalizations l10n) async {
    final household = _household;
    if (household == null) return;
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.householdDeleteQuestion,
      body: l10n.householdDeleteBody(household.name),
      confirmLabel: l10n.householdDelete,
    );
    if (!confirmed || !mounted) return;
    await _run(_Part.leave, 'delete', (h) => _actions.delete(h));
  }

  /// The message under [part], if its last change did not go through.
  Widget? _error(AppLocalizations l10n, _Part part) {
    final text = householdOutcomeText(l10n, _outcomes[part]);
    return text == null ? null : NoteError(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final household = _find(ref.watch(householdsProvider).valueOrNull);
    if (household == null) {
      return SettingsPage(title: l10n.settingsHouseholds, children: const []);
    }
    final session = ref.watch(sessionProvider);
    final me = session is SignedInState ? session.account.userId : null;
    final owner = household.role == 'owner';
    final details = _details;
    final memberCount = details?.members.length ?? household.memberCount;
    final lastMember = memberCount <= 1;
    final nextOwner = owner && me != null ? details?.nextOwner(me) : null;
    final idle = _busy == null;
    final large = largeText(context);
    final nameOutcome = _outcomes[_Part.name];
    final nameRefused =
        nameOutcome is HouseholdRefused &&
        nameOutcome.arbKey == 'householdErrorName';

    final save = ComeloRaisedButton(
      label: l10n.save,
      primary: true,
      onPressed: idle ? _rename : null,
    );
    return SettingsPage(
      title: household.name,
      children: [
        if (owner)
          SettingsSection(
            heading: l10n.householdNameSection,
            first: true,
            children: [
              NoteField(
                key: const ValueKey('household-name'),
                label: l10n.householdName,
                controller: _name,
                error: nameRefused ? l10n.householdErrorName : null,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => idle ? _rename() : null,
              ),
              if (large)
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
              if (!nameRefused) ?_error(l10n, _Part.name),
              if (_saved)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.settingsSaved,
                    style: bodyStyle(size: 14, weight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        SettingsSection(
          heading: l10n.householdMembers,
          first: !owner,
          children: [
            if (details != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final member in details.members)
                    _MemberRow(
                      member: member,
                      you: member.userId == me,
                      actions: owner && member.userId != me
                          ? [
                              ComeloRaisedButton(
                                key: ValueKey('make-owner-${member.userId}'),
                                label: l10n.householdMakeOwner,
                                minHeight: 38,
                                onPressed: idle
                                    ? () => _makeOwner(l10n, member)
                                    : null,
                              ),
                              ComeloRaisedButton(
                                key: ValueKey('remove-${member.userId}'),
                                label: l10n.householdRemove,
                                danger: true,
                                minHeight: 38,
                                onPressed: idle
                                    ? () => _remove(l10n, member)
                                    : null,
                              ),
                            ]
                          : const [],
                    ),
                ],
              )
            else if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_outcomes[_Part.load] != null) ...[
              NoteError(
                _outcomes[_Part.load] is HouseholdOffline
                    ? l10n.householdLoadOffline
                    : householdOutcomeText(l10n, _outcomes[_Part.load])!,
              ),
              Center(child: NoteLink(l10n.retry, onTap: _load)),
            ],
            ?_error(l10n, _Part.members),
            if (!owner) SettingsLead(l10n.householdOwnerOnly, size: 13),
          ],
        ),
        if (owner)
          SettingsSection(
            heading: l10n.householdInvitations,
            children: [
              SettingsLead(l10n.householdInvitationsLead),
              ComeloRaisedButton(
                key: const ValueKey('household-invite'),
                label: l10n.householdInvite,
                trailingIcon: Icons.share_outlined,
                onPressed: idle ? () => _invite(l10n) : null,
              ),
              ?_error(l10n, _Part.invitations),
              for (final invitation in details?.invitations ?? const [])
                _PendingInvitation(
                  invitation: invitation,
                  onCancel: idle ? () => _revoke(invitation) : null,
                ),
            ],
          ),
        SettingsSection(
          heading: l10n.settingsNotifications,
          children: [
            SettingsSwitch(
              key: const ValueKey('household-mute'),
              label: l10n.householdMute,
              hint: l10n.householdMuteHint,
              value: household.notificationsMuted,
              onChanged: idle ? _setMuted : null,
            ),
            ?_error(l10n, _Part.notifications),
          ],
        ),
        SettingsSection(
          heading: lastMember
              ? l10n.householdDelete
              : owner
              ? l10n.householdLeaveOrDelete
              : l10n.householdLeave,
          children: [
            if (!owner)
              SettingsLead(l10n.householdMemberLeaveLead)
            else if (nextOwner != null && !lastMember)
              SettingsLead(l10n.householdNextOwner(nextOwner.name)),
            _leaveButtons(l10n, owner, lastMember, idle, nextOwner),
            if (lastMember) _Reason(l10n.householdLastMember),
            ?_error(l10n, _Part.leave),
          ],
        ),
      ],
    );
  }

  Widget _leaveButtons(
    AppLocalizations l10n,
    bool owner,
    bool lastMember,
    bool idle,
    MemberInfo? nextOwner,
  ) {
    final leave = ComeloRaisedButton(
      key: const ValueKey('household-leave'),
      label: l10n.householdLeave,
      onPressed: idle && !lastMember ? () => _leave(l10n, nextOwner) : null,
    );
    if (!owner) return leave;
    return SheetPair(
      first: leave,
      second: ComeloRaisedButton(
        key: const ValueKey('household-delete'),
        label: lastMember ? l10n.householdDeleteLast : l10n.householdDelete,
        danger: true,
        onPressed: idle ? () => _delete(l10n) : null,
      ),
    );
  }
}

/// Why a control is off, with the sign of a note before it.
class _Reason extends StatelessWidget {
  const _Reason(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 1, right: 6),
        child: Icon(
          Icons.info_outline,
          size: 18,
          color: context.palette.inkMuted,
        ),
      ),
      Expanded(child: SettingsLead(text, size: 13)),
    ],
  );
}

/// The date of [at] written with words, in the time zone of the account.
String _writtenDate(BuildContext context, AppSettings? settings, DateTime at) =>
    DateFormat.yMMMMd(
      writtenDateLocaleOf(context),
    ).format(accountNow(settings, at));

/// A member: the initial in a circle (not with large text), the name, and
/// the role with the day they joined; the owner's [actions] under it.
class _MemberRow extends ConsumerWidget {
  const _MemberRow({
    required this.member,
    required this.you,
    required this.actions,
  });

  final MemberInfo member;
  final bool you;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final large = largeText(context);
    final settings = ref.watch(settingsProvider).valueOrNull;
    final owner = member.role == 'owner';
    final detail = [
      owner ? l10n.householdRoleOwner : l10n.householdRoleMember,
      if (you) l10n.householdYou,
      if (!owner)
        l10n.householdMemberSince(
          _writtenDate(context, settings, member.joinedAt),
        ),
    ].join(' · ');
    final initial = member.name.isEmpty ? '' : member.name.characters.first;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.labelBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (!large) ...[
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.label,
                    border: Border.all(color: palette.labelBorder),
                  ),
                  child: ExcludeSemantics(
                    child: MediaQuery.withNoTextScaling(
                      child: Text(
                        initial,
                        style: handStyle(color: palette.ink, size: 22),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: bodyStyle(size: 16, weight: FontWeight.w600),
                    ),
                    Text(
                      detail,
                      style: bodyStyle(
                        color: palette.inkMuted,
                        size: 13,
                      ).copyWith(height: 1.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.only(left: large ? 0 : 50),
              child: Wrap(spacing: 8, runSpacing: 8, children: actions),
            ),
          ],
        ],
      ),
    );
  }
}

/// An invitation not accepted yet, with the time it expires and the way
/// to cancel it.
class _PendingInvitation extends ConsumerWidget {
  const _PendingInvitation({required this.invitation, required this.onCancel});

  final InvitationInfo invitation;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final settings = ref.watch(settingsProvider).valueOrNull;
    final at = accountNow(settings, invitation.expiresAt);
    final expires = l10n.householdInvitationExpires(
      DateFormat.yMMMMd(writtenDateLocaleOf(context)).format(at),
      DateFormat.Hm(writtenDateLocaleOf(context)).format(at),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.householdPendingInvitation,
          style: bodyStyle(weight: FontWeight.w600),
        ),
        Text(expires, style: bodyStyle(color: palette.inkMuted, size: 13)),
      ],
    );
    final cancel = ComeloRaisedButton(
      key: ValueKey('revoke-${invitation.id}'),
      label: l10n.cancel,
      semanticLabel: l10n.householdCancelInvitation,
      minHeight: 38,
      onPressed: onCancel,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: palette.label,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: palette.labelBorder),
      ),
      child: largeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [text, const SizedBox(height: 8), cancel],
            )
          : Row(
              children: [
                Icon(Icons.link, size: 20, color: palette.ink),
                const SizedBox(width: 8),
                Expanded(child: text),
                const SizedBox(width: 8),
                cancel,
              ],
            ),
    );
  }
}
