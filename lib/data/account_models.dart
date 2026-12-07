// The account of the signed-in person and their households, with the values
// of the API contract kept as strings.

import 'dart:convert';

/// The signed-in person, as `User` of the contract.
class AccountInfo {
  const AccountInfo({
    required this.userId,
    required this.name,
    required this.email,
  });

  final int userId;
  final String name;
  final String email;
}

/// Personal settings, as `Settings` of the contract.
class AppSettings {
  const AppSettings({
    required this.locale,
    required this.timezone,
    required this.showcaseThresholdDays,
    required this.notificationsEnabled,
    required this.notificationTime,
    required this.notificationScope,
    required this.appearance,
  });

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    locale: json['locale'] as String,
    timezone: json['timezone'] as String,
    showcaseThresholdDays: (json['showcase_threshold_days'] as num).toInt(),
    notificationsEnabled: json['notifications_enabled'] as bool,
    notificationTime: json['notification_time'] as String,
    notificationScope: json['notification_scope'] as String,
    appearance: json['appearance'] as String,
  );

  factory AppSettings.decode(String source) => AppSettings.fromJson(
    Map<String, Object?>.from(jsonDecode(source) as Map),
  );

  /// `en` or `it`.
  final String locale;

  /// IANA time zone name.
  final String timezone;
  final int showcaseThresholdDays;
  final bool notificationsEnabled;

  /// `HH:MM`, 24 hours, in [timezone].
  final String notificationTime;

  /// `due_soon` or `threshold`.
  final String notificationScope;
  final String appearance;

  Map<String, Object?> toJson() => {
    'locale': locale,
    'timezone': timezone,
    'showcase_threshold_days': showcaseThresholdDays,
    'notifications_enabled': notificationsEnabled,
    'notification_time': notificationTime,
    'notification_scope': notificationScope,
    'appearance': appearance,
  };

  String encode() => jsonEncode(toJson());

  AppSettings copyWith({
    String? locale,
    String? timezone,
    int? showcaseThresholdDays,
    bool? notificationsEnabled,
    String? notificationTime,
    String? notificationScope,
    String? appearance,
  }) => AppSettings(
    locale: locale ?? this.locale,
    timezone: timezone ?? this.timezone,
    showcaseThresholdDays: showcaseThresholdDays ?? this.showcaseThresholdDays,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    notificationTime: notificationTime ?? this.notificationTime,
    notificationScope: notificationScope ?? this.notificationScope,
    appearance: appearance ?? this.appearance,
  );
}

/// A household the person belongs to.
class HouseholdInfo {
  const HouseholdInfo({
    required this.id,
    required this.name,
    required this.role,
    required this.notificationsMuted,
    required this.memberCount,
  });

  final String id;
  final String name;

  /// `owner` or `member`.
  final String role;
  final bool notificationsMuted;
  final int memberCount;

  HouseholdInfo copyWith({
    String? name,
    String? role,
    bool? notificationsMuted,
    int? memberCount,
  }) => HouseholdInfo(
    id: id,
    name: name ?? this.name,
    role: role ?? this.role,
    notificationsMuted: notificationsMuted ?? this.notificationsMuted,
    memberCount: memberCount ?? this.memberCount,
  );

  @override
  bool operator ==(Object other) =>
      other is HouseholdInfo &&
      other.id == id &&
      other.name == name &&
      other.role == role &&
      other.notificationsMuted == notificationsMuted &&
      other.memberCount == memberCount;

  @override
  int get hashCode =>
      Object.hash(id, name, role, notificationsMuted, memberCount);
}

/// A member of a household, as `Member` of the contract.
class MemberInfo {
  const MemberInfo({
    required this.userId,
    required this.name,
    required this.role,
    required this.joinedAt,
  });

  final int userId;
  final String name;

  /// `owner` or `member`.
  final String role;
  final DateTime joinedAt;
}

/// An invitation to a household. The list of pending invitations carries
/// only [id] and [expiresAt]; [url] and [token] are known right after the
/// invitation is created.
class InvitationInfo {
  const InvitationInfo({
    required this.id,
    this.url,
    this.token,
    required this.expiresAt,
  });

  final String id;
  final String? url;
  final String? token;
  final DateTime expiresAt;
}

/// What an invitation token shows before it is accepted, as
/// `InvitationPreview` of the contract.
class InvitationPreview {
  const InvitationPreview({
    required this.householdName,
    required this.invitedBy,
    required this.valid,
  });

  final String householdName;

  /// Null if the account of the person who invited was deleted.
  final String? invitedBy;

  /// False if the invitation is expired, used or revoked, or the household
  /// was deleted.
  final bool valid;
}
