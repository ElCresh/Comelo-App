// The household, member and invitation endpoints of the server as the rest
// of the app sees them. The generated client and its models are used only
// here.

import 'package:comelo_api/comelo_api.dart' as gen;
import 'package:dio/dio.dart';

import '../data/account_models.dart';
import 'api_error.dart';

/// Every method throws an [ApiFailure] when the call fails.
abstract interface class HouseholdApi {
  /// `createHousehold`: the person becomes its owner.
  Future<HouseholdInfo> create(String name);

  /// `updateHousehold`.
  Future<HouseholdInfo> rename(String id, String name);

  /// `deleteHousehold`.
  Future<void> delete(String id);

  /// `updateMembership`: mutes or unmutes the notifications of the person.
  Future<HouseholdInfo> setMuted(String id, bool muted);

  /// `listMembers`.
  Future<List<MemberInfo>> members(String id);

  /// `removeMember`; with the own [userId] the person leaves.
  Future<void> removeMember(String id, int userId);

  /// `transferOwnership`: the household with the new role of the person.
  Future<HouseholdInfo> transferOwnership(String id, int userId);

  /// `listInvitations`: pending invitations, without url and token.
  Future<List<InvitationInfo>> invitations(String id);

  /// `createInvitation`.
  Future<InvitationInfo> createInvitation(String id);

  /// `revokeInvitation`.
  Future<void> revokeInvitation(String id, String invitationId);

  /// `previewInvitation`: public, no sign-in needed.
  Future<InvitationPreview> preview(String token);

  /// `acceptInvitation`.
  Future<HouseholdInfo> accept(String token);
}

/// [HouseholdApi] over the client generated from the contract.
class GeneratedHouseholdApi implements HouseholdApi {
  GeneratedHouseholdApi(this._api);

  final gen.ComeloApi _api;

  @override
  Future<HouseholdInfo> create(String name) async {
    final response = await _call(
      () => _api.getHouseholdsApi().createHousehold(
        householdCreate: gen.HouseholdCreate((b) => b..name = name),
      ),
    );
    return _household(_required(response.data));
  }

  @override
  Future<HouseholdInfo> rename(String id, String name) async {
    final response = await _call(
      () => _api.getHouseholdsApi().updateHousehold(
        householdId: id,
        householdUpdate: gen.HouseholdUpdate((b) => b..name = name),
      ),
    );
    return _household(_required(response.data));
  }

  @override
  Future<void> delete(String id) async {
    await _call(() => _api.getHouseholdsApi().deleteHousehold(householdId: id));
  }

  @override
  Future<HouseholdInfo> setMuted(String id, bool muted) async {
    final response = await _call(
      () => _api.getHouseholdsApi().updateMembership(
        householdId: id,
        membershipUpdate: gen.MembershipUpdate(
          (b) => b..notificationsMuted = muted,
        ),
      ),
    );
    return _household(_required(response.data));
  }

  @override
  Future<List<MemberInfo>> members(String id) async {
    final response = await _call(
      () => _api.getHouseholdsApi().listMembers(householdId: id),
    );
    return [
      for (final m in _required(response.data))
        MemberInfo(
          userId: m.userId,
          name: m.name,
          role: m.role.name,
          joinedAt: m.joinedAt,
        ),
    ];
  }

  @override
  Future<void> removeMember(String id, int userId) async {
    await _call(
      () =>
          _api.getHouseholdsApi().removeMember(householdId: id, userId: userId),
    );
  }

  @override
  Future<HouseholdInfo> transferOwnership(String id, int userId) async {
    final response = await _call(
      () => _api.getHouseholdsApi().transferOwnership(
        householdId: id,
        ownerTransfer: gen.OwnerTransfer((b) => b..userId = userId),
      ),
    );
    return _household(_required(response.data));
  }

  @override
  Future<List<InvitationInfo>> invitations(String id) async {
    final response = await _call(
      () => _api.getInvitationsApi().listInvitations(householdId: id),
    );
    return [
      for (final i in _required(response.data))
        InvitationInfo(id: i.id, expiresAt: i.expiresAt),
    ];
  }

  @override
  Future<InvitationInfo> createInvitation(String id) async {
    final response = await _call(
      () => _api.getInvitationsApi().createInvitation(householdId: id),
    );
    final i = _required(response.data);
    return InvitationInfo(
      id: i.id,
      url: i.url,
      token: i.token,
      expiresAt: i.expiresAt,
    );
  }

  @override
  Future<void> revokeInvitation(String id, String invitationId) async {
    await _call(
      () => _api.getInvitationsApi().revokeInvitation(
        householdId: id,
        invitationId: invitationId,
      ),
    );
  }

  @override
  Future<InvitationPreview> preview(String token) async {
    final response = await _call(
      () => _api.getInvitationsApi().previewInvitation(token: token),
    );
    final p = _required(response.data);
    return InvitationPreview(
      householdName: p.householdName,
      invitedBy: p.invitedBy,
      valid: p.valid,
    );
  }

  @override
  Future<HouseholdInfo> accept(String token) async {
    final response = await _call(
      () => _api.getInvitationsApi().acceptInvitation(token: token),
    );
    return _household(_required(response.data));
  }

  static HouseholdInfo _household(gen.HouseholdSummary h) => HouseholdInfo(
    id: h.id,
    name: h.name,
    role: h.role.name,
    notificationsMuted: h.notificationsMuted,
    memberCount: h.memberCount,
  );

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw apiFailureFrom(e);
    }
  }

  T _required<T>(T? data) {
    if (data == null) throw const ServerFailure(200, 'empty_body');
    return data;
  }
}
