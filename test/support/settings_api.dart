// The account calls of the settings screens, answering as each test asks
// and recording what was sent.

import 'dart:async';

import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/account_models.dart';

import 'pantry_app.dart';

class SettingsAccountApi extends PantryAccountApi {
  SettingsAccountApi([super.storedSettings]);

  final replaced = <AppSettings>[];
  final updates = <({String name, String email})>[];

  /// The failure of the next calls, or null to answer.
  ApiFailure? failure;

  /// When set, the next change waits for it before answering.
  Completer<void>? gate;

  Future<void> _wait() async {
    final gate = this.gate;
    if (gate == null) return;
    this.gate = null;
    await gate.future;
  }

  /// What the server stores, from what it was sent; by default the same.
  AppSettings Function(AppSettings sent) stored = (sent) => sent;

  @override
  Future<AppSettings> replaceSettings(AppSettings settings) async {
    replaced.add(settings);
    await _wait();
    final failure = this.failure;
    if (failure != null) throw failure;
    return stored(settings);
  }

  @override
  Future<AccountInfo> updateMe({
    required String name,
    required String email,
  }) async {
    updates.add((name: name, email: email));
    await _wait();
    final failure = this.failure;
    if (failure != null) throw failure;
    return AccountInfo(userId: pantryAccount.userId, name: name, email: email);
  }
}
