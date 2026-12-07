// Changes to the account and the settings: online only. The server answers
// first; only what it stored is written on the device.

import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_error.dart';
import '../data/account_models.dart';
import '../providers.dart';

sealed class SettingsOutcome {
  const SettingsOutcome();
}

/// The server stored the change, and so did the device.
final class SettingsSaved extends SettingsOutcome {
  const SettingsSaved();
}

/// The server could not be reached: nothing changed.
final class SettingsOffline extends SettingsOutcome {
  const SettingsOffline();
}

/// The server refused some fields: [fieldKeys] holds, for each field of
/// the contract, the key of the message in the ARB files.
final class SettingsInvalid extends SettingsOutcome {
  const SettingsInvalid(this.fieldKeys);

  final Map<String, String> fieldKeys;
}

/// The server failed or refused the request: nothing changed.
final class SettingsFailed extends SettingsOutcome {
  const SettingsFailed();
}

/// The ARB key of the message for a refused [field] of the contract.
String settingsErrorKey(String field) => switch (field) {
  'name' => 'settingsErrorName',
  'email' => 'settingsErrorEmail',
  'timezone' => 'settingsErrorTimezone',
  'showcase_threshold_days' => 'settingsErrorThreshold',
  'notification_time' => 'settingsErrorTime',
  _ => 'settingsErrorField',
};

class SettingsActions {
  SettingsActions(this._ref);

  final Ref _ref;

  /// Changes the name and the email of the account.
  Future<SettingsOutcome> saveAccount(String name, String email) async {
    final AccountInfo account;
    try {
      account = await _ref
          .read(accountApiProvider)
          .updateMe(name: name, email: email);
    } on ApiFailure catch (e) {
      return _failed(e);
    }
    await _ref.read(pantryStoreProvider).saveAccount(account);
    _ref.read(sessionProvider.notifier).accountChanged(account);
    return const SettingsSaved();
  }

  /// Replaces every setting with [settings].
  Future<SettingsOutcome> saveSettings(AppSettings settings) async {
    final AppSettings stored;
    try {
      stored = await _ref.read(accountApiProvider).replaceSettings(settings);
    } on ApiFailure catch (e) {
      return _failed(e);
    }
    await _ref.read(pantryStoreProvider).saveSettings(stored);
    return const SettingsSaved();
  }

  SettingsOutcome _failed(ApiFailure failure) {
    developer.log(
      'A settings change was not saved',
      name: 'comelo.settings',
      error: failure,
    );
    return switch (failure) {
      NetworkFailure() => const SettingsOffline(),
      ValidationFailure(:final fields) when fields.isNotEmpty =>
        SettingsInvalid({
          for (final field in fields.keys) field: settingsErrorKey(field),
        }),
      UnauthenticatedFailure() => _signedOut(),
      _ => const SettingsFailed(),
    };
  }

  SettingsOutcome _signedOut() {
    _ref.read(sessionProvider.notifier).onUnauthenticated();
    return const SettingsFailed();
  }
}

final settingsActionsProvider = Provider<SettingsActions>(SettingsActions.new);
