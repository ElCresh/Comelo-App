// The instance, sign-in and account endpoints of the server as the rest of
// the app sees them. The generated client and its models are used only here.

import 'package:built_value/serializer.dart';
import 'package:comelo_api/comelo_api.dart' as gen;
import 'package:dio/dio.dart';

import '../data/account_models.dart';
import 'api_error.dart';

/// What the server tells about itself (`Instance` of the contract).
class InstanceInfo {
  const InstanceInfo({required this.registrationOpen, required this.sourceUrl});

  /// Whether anyone can create an account without an invitation.
  final bool registrationOpen;

  /// Where the source code of the running server is published.
  final String sourceUrl;
}

/// A token issued by the server and the person it belongs to.
class TokenGrant {
  const TokenGrant({required this.token, required this.account});

  final String token;
  final AccountInfo account;

  @override
  String toString() => 'TokenGrant(user ${account.userId})';
}

/// Every method throws an [ApiFailure] when the call fails.
abstract interface class AccountApi {
  /// `getInstance`.
  Future<InstanceInfo> instance();

  /// `createToken`. A 422 with `two_factor_required` means [twoFactorCode]
  /// is needed.
  Future<TokenGrant> createToken(
    String email,
    String password,
    String deviceName, {
    String? twoFactorCode,
  });

  /// `register`: creates the account and returns its first token.
  Future<TokenGrant> register(
    String name,
    String email,
    String password,
    String deviceName, {
    String? invitationToken,
  });

  /// `revokeToken`: revokes the token the request is made with.
  Future<void> revokeToken();

  /// `getMe`.
  Future<AccountInfo> me();

  /// `updateMe`: changes the name and the email.
  Future<AccountInfo> updateMe({required String name, required String email});

  /// `getSettings`.
  Future<AppSettings> settings();

  /// `replaceSettings`: returns the settings as the server stored them.
  Future<AppSettings> replaceSettings(AppSettings settings);

  /// `listHouseholds`.
  Future<List<HouseholdInfo>> households();
}

/// [AccountApi] over the client generated from the contract.
class GeneratedAccountApi implements AccountApi {
  GeneratedAccountApi(this._api);

  final gen.ComeloApi _api;

  @override
  Future<InstanceInfo> instance() async {
    final response = await _call(() => _api.getInstanceApi().getInstance());
    final instance = _required(response.data);
    return InstanceInfo(
      registrationOpen: instance.registrationOpen,
      sourceUrl: instance.sourceUrl,
    );
  }

  @override
  Future<TokenGrant> createToken(
    String email,
    String password,
    String deviceName, {
    String? twoFactorCode,
  }) async {
    final request = gen.TokenRequest(
      (b) => b
        ..email = email
        ..password = password
        ..deviceName = deviceName
        ..twoFactorCode = twoFactorCode,
    );
    final response = await _call(
      () => _api.getAuthApi().createToken(tokenRequest: request),
    );
    return _grant(_required(response.data));
  }

  @override
  Future<TokenGrant> register(
    String name,
    String email,
    String password,
    String deviceName, {
    String? invitationToken,
  }) async {
    final request = gen.RegisterRequest(
      (b) => b
        ..name = name
        ..email = email
        ..password = password
        ..deviceName = deviceName
        ..invitationToken = invitationToken,
    );
    final response = await _call(
      () => _api.getAuthApi().register(registerRequest: request),
    );
    return _grant(_required(response.data));
  }

  @override
  Future<void> revokeToken() async {
    await _call(() => _api.getAuthApi().revokeToken());
  }

  @override
  Future<AccountInfo> me() async {
    final response = await _call(() => _api.getAccountApi().getMe());
    return _account(_required(response.data));
  }

  @override
  Future<AccountInfo> updateMe({
    required String name,
    required String email,
  }) async {
    final request = gen.UserUpdate(
      (b) => b
        ..name = name
        ..email = email,
    );
    final response = await _call(
      () => _api.getAccountApi().updateMe(userUpdate: request),
    );
    return _account(_required(response.data));
  }

  @override
  Future<AppSettings> replaceSettings(AppSettings settings) async {
    final body =
        _api.serializers.deserialize(
              settings.toJson(),
              specifiedType: const FullType(gen.Settings),
            )
            as gen.Settings;
    final response = await _call(
      () => _api.getSettingsApi().replaceSettings(settings: body),
    );
    return AppSettings.fromJson(_json(_required(response.data), gen.Settings));
  }

  @override
  Future<AppSettings> settings() async {
    final response = await _call(() => _api.getSettingsApi().getSettings());
    return AppSettings.fromJson(_json(_required(response.data), gen.Settings));
  }

  @override
  Future<List<HouseholdInfo>> households() async {
    final response = await _call(
      () => _api.getHouseholdsApi().listHouseholds(),
    );
    return [
      for (final household in _required(response.data))
        _household(_json(household, gen.HouseholdSummary)),
    ];
  }

  TokenGrant _grant(gen.TokenResponse response) =>
      TokenGrant(token: response.token, account: _account(response.user));

  static AccountInfo _account(gen.User user) =>
      AccountInfo(userId: user.id, name: user.name, email: user.email);

  static HouseholdInfo _household(Map<String, Object?> json) => HouseholdInfo(
    id: json['id'] as String,
    name: json['name'] as String,
    role: json['role'] as String,
    notificationsMuted: json['notifications_muted'] as bool,
    memberCount: (json['member_count'] as num).toInt(),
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

  // The generated models are turned back into the JSON of the contract,
  // which the app types read.
  Map<String, Object?> _json(Object model, Type type) =>
      Map<String, Object?>.from(
        _api.serializers.serialize(model, specifiedType: FullType(type)) as Map,
      );
}
