// Changes to the households, their members and their invitations: online
// only. The server answers first; only what it stored is written on the
// device, inside the session that made the request.

import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_error.dart';
import '../api/household_api.dart';
import '../data/account_models.dart';
import '../providers.dart';
import '../sync/engine/sync_engine.dart';
import 'session.dart';

sealed class HouseholdOutcome {
  const HouseholdOutcome();
}

/// The server made the change, and the device stored what it answered.
/// [invitation] is the invitation just created, with its link; [details]
/// the members and the invitations just read; [household] the household
/// an invitation lets the person in.
final class HouseholdDone extends HouseholdOutcome {
  const HouseholdDone({this.invitation, this.details, this.household});

  final InvitationInfo? invitation;
  final HouseholdDetails? details;
  final HouseholdInfo? household;
}

/// The server could not be reached: nothing changed.
final class HouseholdOffline extends HouseholdOutcome {
  const HouseholdOffline();
}

/// The server refused the change for a reason the person can read: [arbKey]
/// is the key of the message in the ARB files.
final class HouseholdRefused extends HouseholdOutcome {
  const HouseholdRefused(this.arbKey);

  final String arbKey;
}

/// The server failed, or the answer could not be stored: nothing changed
/// on the device.
final class HouseholdFailed extends HouseholdOutcome {
  const HouseholdFailed();
}

/// The members of a household, oldest first, and its pending invitations
/// (only the owner sees them).
class HouseholdDetails {
  const HouseholdDetails({required this.members, required this.invitations});

  final List<MemberInfo> members;
  final List<InvitationInfo> invitations;

  /// Who becomes the owner if [ownerId] leaves: the member who joined
  /// first, ties to the lowest id, as the server decides.
  MemberInfo? nextOwner(int ownerId) {
    final others = [
      for (final m in members)
        if (m.userId != ownerId) m,
    ]..sort(byJoining);
    return others.firstOrNull;
  }

  static int byJoining(MemberInfo a, MemberInfo b) {
    final byTime = a.joinedAt.compareTo(b.joinedAt);
    return byTime != 0 ? byTime : a.userId.compareTo(b.userId);
  }
}

/// The ARB key of the refusal of the server [code], or null when the code
/// has no message of its own.
String? householdRefusalKey(String? code) => switch (code) {
  'last_member' => 'householdLastMember',
  'already_member' => _alreadyMember,
  _ => null,
};

/// The person already belongs to the household of the invitation.
const _alreadyMember = 'inviteAlreadyMember';

class HouseholdActions {
  HouseholdActions(this._ref);

  final Ref _ref;

  SessionController get _session => _ref.read(sessionProvider.notifier);
  HouseholdApi get _api => _ref.read(householdApiProvider);

  /// Creates a household of which the person is the owner.
  Future<HouseholdOutcome> create(String name) =>
      _run(null, () => _api.create(name), store: (created) => created);

  Future<HouseholdOutcome> rename(HouseholdInfo household, String name) => _run(
    household,
    () => _api.rename(household.id, name),
    store: (renamed) => renamed,
  );

  /// Mutes or unmutes the notifications of the person for [household].
  Future<HouseholdOutcome> setMuted(HouseholdInfo household, bool muted) =>
      _run(
        household,
        () => _api.setMuted(household.id, muted),
        store: (changed) => changed,
      );

  /// The members and, for the owner, the pending invitations. The member
  /// count and the role of the person are stored as the server tells them.
  Future<HouseholdOutcome> details(HouseholdInfo household) => _run(
    household,
    () async {
      final members = await _api.members(household.id);
      var invitations = const <InvitationInfo>[];
      final me = _userId;
      final role = members.where((m) => m.userId == me).firstOrNull?.role;
      if ((role ?? household.role) == 'owner') {
        invitations = await _api.invitations(household.id);
      }
      return (
        details: HouseholdDetails(
          members: [...members]..sort(HouseholdDetails.byJoining),
          invitations: invitations,
        ),
        household: household.copyWith(memberCount: members.length, role: role),
      );
    },
    store: (answer) => answer.household == household ? null : answer.household,
    done: (answer) => HouseholdDone(details: answer.details),
  );

  /// Leaves [household]; it is then removed from the device. An owner
  /// leaves the role to the member who joined first.
  Future<HouseholdOutcome> leave(HouseholdInfo household) {
    final me = _userId;
    if (me == null) return Future.value(const HouseholdFailed());
    return _run(
      household,
      () => _api.removeMember(household.id, me),
      remove: true,
    );
  }

  /// Deletes [household] for every member; it is then removed from the
  /// device.
  Future<HouseholdOutcome> delete(HouseholdInfo household) =>
      _run(household, () => _api.delete(household.id), remove: true);

  /// Removes the member [userId] from [household].
  Future<HouseholdOutcome> removeMember(HouseholdInfo household, int userId) =>
      _run(
        household,
        () => _api.removeMember(household.id, userId),
        // A 404 here: the person removed is no longer a member (they left
        // meanwhile), while the person removing them still is.
        notFound: 'householdMemberGone',
        // The server answers with no body: one member less.
        store: (_) => household.copyWith(
          memberCount: household.memberCount > 1
              ? household.memberCount - 1
              : 1,
        ),
      );

  /// Makes [userId] the owner of [household]; the person becomes a member.
  Future<HouseholdOutcome> transferOwnership(
    HouseholdInfo household,
    int userId,
  ) => _run(
    household,
    () => _api.transferOwnership(household.id, userId),
    // A 404 here: the person is still a member but no longer the owner
    // (the role passed on from another device).
    notFound: 'householdNoLongerOwner',
    store: (changed) => changed,
  );

  /// Creates an invitation; [HouseholdDone.invitation] carries its link.
  Future<HouseholdOutcome> invite(HouseholdInfo household) => _run(
    household,
    () => _api.createInvitation(household.id),
    done: (invitation) => HouseholdDone(invitation: invitation),
  );

  Future<HouseholdOutcome> revokeInvitation(
    HouseholdInfo household,
    String invitationId,
  ) => _run(
    household,
    () => _api.revokeInvitation(household.id, invitationId),
    // A 404 here: the invitation is no longer pending.
    notFound: 'householdInvitationGone',
  );

  /// Joins the household of the invitation [token]; it is stored and synced
  /// soon after, and [HouseholdDone.household] carries it. When the person
  /// is already a member, the household stored here named [householdName]
  /// is answered instead, if there is one. A 404 means the invitation is
  /// unknown or no longer valid: refused with `inviteInvalid`.
  Future<HouseholdOutcome> acceptInvitation(
    String token, {
    String? householdName,
  }) async {
    final outcome = await _run(
      null,
      () => _api.accept(token),
      store: (joined) => joined,
      notFound: 'inviteInvalid',
      done: (joined) => HouseholdDone(household: joined),
    );
    if (outcome case HouseholdRefused(arbKey: _alreadyMember)) {
      // The server does not tell which household: the one with the name of
      // the invitation, among those of the person. With none of that name
      // on the device the refusal is told as it is.
      try {
        final households = await _ref
            .read(pantryStoreProvider)
            .watchHouseholds()
            .first;
        final joined = households
            .where((h) => h.name == householdName)
            .firstOrNull;
        if (joined != null) return HouseholdDone(household: joined);
      } catch (e, stack) {
        _logUnexpected('The households could not be read', e, stack);
      }
    }
    return outcome;
  }

  int? get _userId => switch (_ref.read(sessionProvider)) {
    SignedInState(:final account) => account.userId,
    _ => null,
  };

  /// Sends [request] about [household] (null to create one), then stores
  /// the household that [store] makes of the answer, or removes [household]
  /// with [remove], unless the session that sent the request is over by
  /// then. A household stored is synced soon after.
  ///
  /// A 404 means that the person is no longer a member, and the household
  /// leaves the device, unless the request has a [notFound] refusal (the
  /// ARB key of its message): there a 404 is about something else, and
  /// nothing changes on the device.
  Future<HouseholdOutcome> _run<T>(
    HouseholdInfo? household,
    Future<T> Function() request, {
    HouseholdInfo? Function(T answer)? store,
    bool remove = false,
    String? notFound,
    HouseholdOutcome Function(T answer)? done,
  }) async {
    final generation = _session.generation;
    final T answer;
    try {
      answer = await request();
    } on ApiFailure catch (e) {
      return _failed(
        e,
        generation,
        household,
        remove: remove,
        notFound: notFound,
      );
    } catch (e, stack) {
      _logUnexpected('A household change failed', e, stack);
      return const HouseholdFailed();
    }
    try {
      if (remove && household != null) {
        _ref.read(householdGoneNoticesProvider.notifier).leftHere(household.id);
        final stored = await _session.storeHouseholdChange(
          removedId: household.id,
          generation: generation,
        );
        if (!stored) return const HouseholdFailed();
      }
      final changed = store?.call(answer);
      if (changed != null) {
        final stored = await _session.storeHouseholdChange(
          household: changed,
          generation: generation,
        );
        if (!stored) return const HouseholdFailed();
        _ref.read(syncSchedulerProvider).requestSoon(changed.id);
      }
      return done?.call(answer) ?? const HouseholdDone();
    } catch (e, stack) {
      _logUnexpected('A household change could not be stored', e, stack);
      return const HouseholdFailed();
    }
  }

  Future<HouseholdOutcome> _failed(
    ApiFailure failure,
    int generation,
    HouseholdInfo? household, {
    required bool remove,
    required String? notFound,
  }) async {
    developer.log(
      'A household change was not made',
      name: 'comelo.households',
      error: failure,
    );
    switch (failure) {
      case NetworkFailure():
        return const HouseholdOffline();
      case UnauthenticatedFailure():
        _session.unauthenticatedIn(generation);
        return const HouseholdFailed();
      case NotFoundFailure() when notFound != null:
        return HouseholdRefused(notFound);
      case NotFoundFailure() when household != null:
        return _gone(household, generation, leaving: remove);
      case ValidationFailure(:final fields) when fields.containsKey('name'):
        return const HouseholdRefused('householdErrorName');
      case ValidationFailure(:final fields) when fields.containsKey('user_id'):
        return const HouseholdRefused('householdMemberGone');
      case ServerFailure(status: 403):
        return const HouseholdRefused('householdForbidden');
      case ServerFailure(:final code) when householdRefusalKey(code) != null:
        return HouseholdRefused(householdRefusalKey(code)!);
      default:
        return const HouseholdFailed();
    }
  }

  /// The person is no longer a member of [household]: it is removed from
  /// the device. When [leaving] it, that is what the person wanted; else it
  /// is told as a sync that finds the household gone.
  Future<HouseholdOutcome> _gone(
    HouseholdInfo household,
    int generation, {
    required bool leaving,
  }) async {
    try {
      if (leaving) {
        _ref.read(householdGoneNoticesProvider.notifier).leftHere(household.id);
      }
      final stored = await _session.storeHouseholdChange(
        removedId: household.id,
        generation: generation,
      );
      if (!stored) return const HouseholdFailed();
    } catch (e, stack) {
      _logUnexpected('A household gone could not be removed', e, stack);
      return const HouseholdFailed();
    }
    if (leaving) return const HouseholdDone();
    _ref.read(reportSyncResultProvider)(
      SyncHouseholdGone(household.id, household.name),
    );
    return const HouseholdRefused('householdNotMember');
  }

  /// Logs only the type of [error]: its text could carry personal data.
  void _logUnexpected(String message, Object error, StackTrace stack) =>
      developer.log(
        '$message (${error.runtimeType})',
        name: 'comelo.households',
        stackTrace: stack,
      );
}

final householdActionsProvider = Provider<HouseholdActions>(
  HouseholdActions.new,
);
