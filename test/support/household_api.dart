// The household calls, answering as each test asks and recording what was
// sent.

import 'dart:async';

import 'package:comelo/api/household_api.dart';
import 'package:comelo/data/account_models.dart';

import 'pantry_app.dart';

const beachHome = 'bbbbbbbb-0000-4000-8000-000000000002';

const homeHousehold = HouseholdInfo(
  id: pantryHome,
  name: 'Home',
  role: 'owner',
  notificationsMuted: false,
  memberCount: 1,
);

const beachHousehold = HouseholdInfo(
  id: beachHome,
  name: 'Beach house',
  role: 'owner',
  notificationsMuted: false,
  memberCount: 3,
);

const inviteUrl = 'https://comelo.test/invite/Zk3vQ9tLw2XbN7cRfY4m';

class FakeHouseholdApi implements HouseholdApi {
  /// Every call, as `method id [argument]`.
  final calls = <String>[];

  /// The members of each household; by default only the person, owner.
  final membersOf = <String, List<MemberInfo>>{};

  /// The pending invitations of each household.
  final invitationsOf = <String, List<InvitationInfo>>{};

  /// The failure of the next calls (an API failure, or any other error),
  /// or null to answer.
  Object? failure;

  /// The failure of the calls to one method only.
  final failures = <String, Object>{};

  /// When set, the next call waits for it before answering.
  Completer<void>? gate;

  Future<void> _answer(String method, String call) async {
    calls.add(call);
    final gate = this.gate;
    if (gate != null) {
      this.gate = null;
      await gate.future;
    }
    final failure = failures[method] ?? this.failure;
    if (failure != null) throw failure;
  }

  @override
  Future<HouseholdInfo> create(String name) async {
    await _answer('create', 'create $name');
    return HouseholdInfo(
      id: 'cccccccc-0000-4000-8000-000000000003',
      name: name,
      role: 'owner',
      notificationsMuted: false,
      memberCount: 1,
    );
  }

  @override
  Future<HouseholdInfo> rename(String id, String name) async {
    await _answer('rename', 'rename $id $name');
    return _known(id).copyWith(name: name);
  }

  @override
  Future<void> delete(String id) => _answer('delete', 'delete $id');

  @override
  Future<HouseholdInfo> setMuted(String id, bool muted) async {
    await _answer('setMuted', 'setMuted $id $muted');
    return _known(id).copyWith(notificationsMuted: muted);
  }

  @override
  Future<List<MemberInfo>> members(String id) async {
    await _answer('members', 'members $id');
    return membersOf[id] ?? [_me('owner')];
  }

  @override
  Future<void> removeMember(String id, int userId) =>
      _answer('removeMember', 'removeMember $id $userId');

  @override
  Future<HouseholdInfo> transferOwnership(String id, int userId) async {
    await _answer('transferOwnership', 'transferOwnership $id $userId');
    return _known(id).copyWith(role: 'member');
  }

  @override
  Future<List<InvitationInfo>> invitations(String id) async {
    await _answer('invitations', 'invitations $id');
    return invitationsOf[id] ?? const [];
  }

  @override
  Future<InvitationInfo> createInvitation(String id) async {
    await _answer('createInvitation', 'createInvitation $id');
    return InvitationInfo(
      id: 'dddddddd-0000-4000-8000-000000000004',
      url: inviteUrl,
      token: 'Zk3vQ9tLw2XbN7cRfY4m',
      expiresAt: DateTime.utc(2026, 12, 14, 17, 30),
    );
  }

  @override
  Future<void> revokeInvitation(String id, String invitationId) =>
      _answer('revokeInvitation', 'revokeInvitation $id $invitationId');

  /// What `preview` answers.
  InvitationPreview invitation = const InvitationPreview(
    householdName: 'Beach house',
    invitedBy: 'Giulia',
    valid: true,
  );

  /// The household `accept` joins.
  HouseholdInfo joined = beachHousehold.copyWith(role: 'member');

  @override
  Future<InvitationPreview> preview(String token) async {
    await _answer('preview', 'preview $token');
    return invitation;
  }

  @override
  Future<HouseholdInfo> accept(String token) async {
    await _answer('accept', 'accept $token');
    return joined;
  }

  /// Answers about [id] start from the households of the tests.
  HouseholdInfo _known(String id) =>
      id == beachHome ? beachHousehold : homeHousehold;
}

MemberInfo _me(String role) => MemberInfo(
  userId: pantryAccount.userId,
  name: pantryAccount.name,
  role: role,
  joinedAt: DateTime.utc(2026, 1, 1),
);

/// The person as a member of a household, with [role].
MemberInfo meAs(String role) => _me(role);

MemberInfo member(int userId, String name, DateTime joinedAt) =>
    MemberInfo(userId: userId, name: name, role: 'member', joinedAt: joinedAt);
