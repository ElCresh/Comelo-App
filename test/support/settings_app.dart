// A settings screen over the account of the pantry app, with the calls to
// the server and the links opened recorded.

import 'package:comelo/data/account_models.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'fake_notifications.dart';
import 'pantry_app.dart';
import 'settings_api.dart';

class SettingsApp {
  final app = PantryApp();
  late SettingsAccountApi api;
  final opened = <Uri>[];

  Future<void> start(
    WidgetTester tester,
    Widget home, {
    Locale locale = const Locale('en'),
    double scale = 1,
    Brightness brightness = Brightness.light,
    AppSettings settings = pantrySettings,
    bool wholeApp = false,
    List<HouseholdInfo>? households,
    List<Override> overrides = const [],
    FakeNotificationPlatform? notifications,
  }) async {
    api = SettingsAccountApi(settings);
    await app.start(
      tester,
      SyncState(),
      home: home,
      api: api,
      locale: locale,
      scale: scale,
      brightness: brightness,
      settings: settings,
      wholeApp: wholeApp,
      households: households,
      notifications: notifications,
      overrides: [
        openUrlProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
        ...overrides,
      ],
    );
  }

  Future<AppSettings?> storedSettings(WidgetTester tester) =>
      tester.runAsync(() => app.store.watchSettings().first).then((s) => s!);

  Future<AccountInfo?> storedAccount(WidgetTester tester) =>
      tester.runAsync(app.store.account).then((a) => a!);

  Future<void> stop(WidgetTester tester) => app.stop(tester);
}

/// Registers a test with a [SettingsApp] started by the test and stopped
/// after it.
void settingsTest(
  String description,
  Future<void> Function(WidgetTester tester, SettingsApp app) body,
) {
  testWidgets(description, (tester) async {
    final app = SettingsApp();
    await body(tester, app);
    await app.stop(tester);
  });
}

/// The setup of every settings test file.
void setUpSettingsTests() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);
}

Future<AppLocalizations> l10nFor(Locale locale) =>
    AppLocalizations.delegate.load(locale);

/// Scrolls [finder] into view and taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settle(tester);
}
