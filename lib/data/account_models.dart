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
}
