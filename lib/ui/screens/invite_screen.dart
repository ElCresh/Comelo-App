import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/household_actions.dart';
import '../../account/session.dart';
import '../../api/api_error.dart';
import '../../data/account_models.dart';
import '../../invite/invite_links.dart';
import '../../l10n/app_localizations.dart';
import '../../pantry/pantry_view.dart';
import '../../providers.dart';
import '../widgets/item_sheet.dart';
import '../widgets/pinned_note.dart';
import 'auth/register_screen.dart';
import 'auth/sign_in_screen.dart';

/// Why the invitation cannot be shown or accepted now.
enum _Problem { invalid, alreadyMember, offline, failed }

/// The invitation waiting in [pendingInviteProvider]: the household and who
/// invited. Someone signed in joins it here; without a session the person
/// signs in or creates an account first, and the invitation is accepted
/// when they are back. Joined, the household is stored, shown, and the
/// page closes.
class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key});

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  /// The token shown; another one arriving starts over.
  String? _token;
  InvitationPreview? _preview;
  _Problem? _problem;
  bool _loading = false;
  bool _joining = false;
  bool _closing = false;

  PendingInvite get _pending => ref.read(pendingInviteProvider.notifier);

  @override
  void initState() {
    super.initState();
    ref.listenManual<String?>(
      pendingInviteProvider,
      (_, token) => _arrived(token),
      fireImmediately: true,
    );
  }

  void _arrived(String? token) {
    if (token == null || token == _token) return;
    void reset() {
      _token = token;
      _preview = null;
      _problem = null;
      _loading = true;
      _joining = false;
    }

    // The first token comes while the page is being made.
    if (_token == null) {
      reset();
    } else {
      setState(reset);
    }
    scheduleMicrotask(() => _start(token));
  }

  Future<void> _start(String token) async {
    if (!mounted || token != _token) return;
    final signedIn = ref.read(sessionProvider) is SignedInState;
    if (signedIn && _pending.followUp == InviteFollowUp.joinedOnRegistration) {
      await _joinedOnRegistration();
      return;
    }
    await _load(token);
    if (!mounted || token != _token) return;
    final preview = _preview;
    if (preview != null &&
        preview.valid &&
        ref.read(sessionProvider) is SignedInState &&
        _pending.followUp == InviteFollowUp.acceptOnSignIn) {
      await _join();
    }
  }

  Future<void> _load(String token) async {
    setState(() {
      _loading = true;
      _problem = null;
    });
    InvitationPreview? preview;
    _Problem? problem;
    try {
      preview = await ref.read(householdApiProvider).preview(token);
      if (!preview.valid) problem = _Problem.invalid;
    } on NotFoundFailure {
      problem = _Problem.invalid;
    } on NetworkFailure {
      problem = _Problem.offline;
    } on ApiFailure catch (e) {
      developer.log(
        'The invitation could not be read',
        name: 'comelo.invite',
        error: e,
      );
      problem = _Problem.failed;
    } catch (e, stack) {
      developer.log(
        'The invitation could not be read (${e.runtimeType})',
        name: 'comelo.invite',
        stackTrace: stack,
      );
      problem = _Problem.failed;
    }
    if (!mounted || token != _token) return;
    setState(() {
      _loading = false;
      _preview = preview;
      _problem = problem;
    });
  }

  Future<void> _join() async {
    final token = _token;
    final preview = _preview;
    if (token == null || preview == null || _joining) return;
    _pending.followUp = InviteFollowUp.none;
    setState(() {
      _joining = true;
      _problem = null;
    });
    final outcome = await ref
        .read(householdActionsProvider)
        .acceptInvitation(token, householdName: preview.householdName);
    if (!mounted || token != _token) return;
    if (outcome case HouseholdDone(:final household)) {
      await _finish(household?.id);
      return;
    }
    setState(() {
      _joining = false;
      _problem = switch (outcome) {
        HouseholdOffline() => _Problem.offline,
        HouseholdRefused(arbKey: 'inviteInvalid') => _Problem.invalid,
        HouseholdRefused(arbKey: 'inviteAlreadyMember') =>
          _Problem.alreadyMember,
        _ => _Problem.failed,
      };
    });
  }

  /// The account was created with the invitation, so the server already
  /// added the person: the household they joined is the one where they are
  /// not the owner, as a new account owns only its own.
  Future<void> _joinedOnRegistration() async {
    String? joined;
    try {
      final households = await ref
          .read(pantryStoreProvider)
          .watchHouseholds()
          .first;
      joined = households.where((h) => h.role == 'member').firstOrNull?.id;
    } catch (e, stack) {
      developer.log(
        'The households could not be read (${e.runtimeType})',
        name: 'comelo.invite',
        stackTrace: stack,
      );
    }
    if (!mounted) return;
    await _finish(joined);
  }

  /// Shows [householdId], if any, forgets the invitation and closes.
  Future<void> _finish(String? householdId) async {
    if (householdId != null) {
      await ref.read(activeHouseholdProvider.notifier).choose(householdId);
    }
    if (!mounted) return;
    _discard();
  }

  /// Forgets the invitation and closes the page, also when it is not on
  /// top.
  void _discard() {
    _pending.clear();
    if (_closing) return;
    _closing = true;
    final route = ModalRoute.of(context);
    if (route != null && route.isActive) {
      Navigator.of(context).removeRoute(route);
    }
  }

  /// Opens [screen] to sign in or create an account; the invitation is
  /// accepted on the way back only if that ended with a session. Left
  /// without one, a later sign-in shows the invitation and asks again.
  Future<void> _signIn(Widget screen) async {
    final pending = _pending;
    final container = ProviderScope.containerOf(context, listen: false);
    pending.followUp = InviteFollowUp.acceptOnSignIn;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (container.read(sessionProvider) is! SignedInState) {
      pending.followUp = InviteFollowUp.none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final signedIn = ref.watch(sessionProvider) is SignedInState;
    final preview = _preview;
    final problem = _problem;
    final usable =
        preview != null &&
        preview.valid &&
        problem != _Problem.invalid &&
        problem != _Problem.alreadyMember;
    return PinnedNote(
      children: [
        NoteTitle(l10n.inviteTitle),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else ...[
          if (usable)
            NoteLead(switch (preview.invitedBy) {
              final inviter? => l10n.inviteFrom(inviter, preview.householdName),
              null => l10n.inviteToJoin(preview.householdName),
            }),
          if (problem != null) NoteError(_message(l10n, problem)),
          if (usable && signedIn)
            ComeloRaisedButton(
              key: const ValueKey('invite-join'),
              label: l10n.inviteJoin,
              primary: true,
              onPressed: _joining ? null : _join,
            ),
          if (usable && !signedIn) ...[
            NoteLead(l10n.inviteNeedsAccount),
            ComeloRaisedButton(
              key: const ValueKey('invite-sign-in'),
              label: l10n.signIn,
              primary: true,
              onPressed: () => _signIn(const SignInScreen()),
            ),
            // Offered also when registration is closed: an invitation lets
            // the person in.
            ComeloRaisedButton(
              key: const ValueKey('invite-register'),
              label: l10n.createAccount,
              onPressed: () => _signIn(RegisterScreen(invitationToken: _token)),
            ),
          ],
          if (preview == null &&
              problem != _Problem.invalid &&
              problem != _Problem.alreadyMember)
            NoteLink(
              l10n.retry,
              onTap: () {
                final token = _token;
                if (token != null) _load(token);
              },
            ),
          if (usable)
            NoteLink(l10n.close, onTap: _joining ? null : _discard)
          else
            ComeloRaisedButton(
              key: const ValueKey('invite-close'),
              label: l10n.close,
              onPressed: _discard,
            ),
        ],
      ],
    );
  }

  String _message(AppLocalizations l10n, _Problem problem) => switch (problem) {
    _Problem.invalid => l10n.inviteInvalid,
    _Problem.alreadyMember => l10n.inviteAlreadyMember,
    _Problem.offline => l10n.inviteOffline,
    _Problem.failed => l10n.householdFailed,
  };
}
