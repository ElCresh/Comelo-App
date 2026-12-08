import 'package:comelo/api/api_error.dart';
import 'package:comelo/notifications/notification_scheduler.dart';
import 'package:comelo/ui/screens/settings/preferences_section.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_notifications.dart';
import '../../../support/pantry_app.dart';
import '../../../support/settings_app.dart';

void main() {
  setUpSettingsTests();

  final threshold = find.byKey(const ValueKey('settings-threshold'));

  Future<void> save(WidgetTester tester) async {
    final l10n = await l10nFor(const Locale('en'));
    await tapVisible(tester, find.text(l10n.save));
  }

  settingsTest('shows the stored preferences', (tester, app) async {
    await app.start(tester, const PreferencesSection());
    final l10n = await l10nFor(const Locale('en'));

    expect(find.text(l10n.settingsPreferences), findsOneWidget);
    expect(find.text('Europe/Rome'), findsOneWidget);
    expect(tester.widget<TextField>(threshold).controller!.text, '5');
    expect(find.text('07:30'), findsOneWidget);
  });

  settingsTest('offline the form keeps what was written, and a later '
      'save works', (tester, app) async {
    await app.start(tester, const PreferencesSection());
    final l10n = await l10nFor(const Locale('en'));
    app.api.failure = const NetworkFailure();

    await tester.enterText(threshold, '12');
    await save(tester);

    expect(find.text(l10n.settingsOffline), findsOneWidget);
    expect(tester.widget<TextField>(threshold).controller!.text, '12');
    expect((await app.storedSettings(tester))!.showcaseThresholdDays, 5);

    app.api.failure = null;
    await save(tester);

    expect(find.text(l10n.settingsOffline), findsNothing);
    expect(find.text(l10n.settingsSaved), findsOneWidget);
    expect((await app.storedSettings(tester))!.showcaseThresholdDays, 12);
  });

  settingsTest('a failure to store the answer leaves Save usable', (
    tester,
    app,
  ) async {
    await app.start(tester, const PreferencesSection());
    final l10n = await l10nFor(const Locale('en'));
    // The device can no longer store the settings.
    await tester.runAsync(app.app.store.wipe);
    await settle(tester);

    await save(tester);

    expect(find.text(l10n.settingsFailed), findsOneWidget);
    final button = tester.widget<ComeloRaisedButton>(
      find.widgetWithText(ComeloRaisedButton, l10n.save),
    );
    expect(button.onPressed, isNotNull);
  });

  for (final days in ['0', '31', '']) {
    settingsTest('"$days" days is not saved', (tester, app) async {
      await app.start(tester, const PreferencesSection());
      final l10n = await l10nFor(const Locale('en'));

      await tester.enterText(threshold, days);
      await save(tester);

      expect(find.text(l10n.settingsErrorThreshold), findsOneWidget);
      expect(app.api.replaced, isEmpty);
    });
  }

  settingsTest('the steppers stay within 1 and 30', (tester, app) async {
    await app.start(
      tester,
      const PreferencesSection(),
      settings: pantrySettings.copyWith(showcaseThresholdDays: 30),
    );

    await tapVisible(tester, find.byKey(const ValueKey('settings-more')));
    expect(tester.widget<TextField>(threshold).controller!.text, '30');
    await tapVisible(tester, find.byKey(const ValueKey('settings-less')));
    expect(tester.widget<TextField>(threshold).controller!.text, '29');
  });

  settingsTest('a refused time zone shows under its field', (
    tester,
    app,
  ) async {
    await app.start(tester, const PreferencesSection());
    final l10n = await l10nFor(const Locale('en'));
    app.api.failure = const ValidationFailure(null, {
      'timezone': ['bad'],
    });

    await save(tester);

    expect(find.text(l10n.settingsErrorTimezone), findsOneWidget);
    expect(find.text('bad'), findsNothing);
  });

  settingsTest('every field is sent', (tester, app) async {
    await app.start(tester, const PreferencesSection());
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, find.text(l10n.settingsLanguageItalian));
    await tapVisible(tester, find.text(l10n.settingsDailyNotification));
    await tapVisible(tester, find.text(l10n.settingsScopeDueSoon));
    await tapVisible(tester, find.text('Europe/Rome'));
    await tester.enterText(
      find.byKey(const ValueKey('settings-timezone-search')),
      'tokyo',
    );
    await settle(tester);
    await tester.tap(find.text('Asia/Tokyo'));
    await settle(tester);
    await save(tester);

    final sent = app.api.replaced.single;
    expect(sent.locale, 'it');
    expect(sent.timezone, 'Asia/Tokyo');
    expect(sent.notificationsEnabled, isTrue);
    expect(sent.notificationScope, 'due_soon');
    expect(sent.notificationTime, '07:30');
    expect(sent.appearance, pantrySettings.appearance);
    expect((await app.storedSettings(tester))!.timezone, 'Asia/Tokyo');
  });

  final enabled = pantrySettings.copyWith(notificationsEnabled: true);

  settingsTest('turning the notifications on asks for the permission', (
    tester,
    app,
  ) async {
    await app.start(tester, const PreferencesSection());
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, find.text(l10n.settingsDailyNotification));

    expect(app.app.notifications.calls, contains('requestPermission'));
    final asked = await tester.runAsync(
      () => app.app.store.preference(notificationPermissionAskedKey),
    );
    expect(asked, isNotNull);
  });

  settingsTest('turning them off does not ask', (tester, app) async {
    await app.start(tester, const PreferencesSection(), settings: enabled);
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, find.text(l10n.settingsDailyNotification));

    expect(app.app.notifications.calls, isNot(contains('requestPermission')));
  });

  settingsTest('a refused permission is told, with the way to the settings '
      'of the system', (tester, app) async {
    await app.start(
      tester,
      const PreferencesSection(),
      settings: enabled,
      notifications: FakeNotificationPlatform(allowed: false),
    );
    final l10n = await l10nFor(const Locale('en'));

    expect(find.text(l10n.settingsNotificationsDenied), findsOneWidget);
    await tapVisible(tester, find.text(l10n.settingsOpenSystemSettings));
    expect(app.app.notifications.calls, contains('openSettings'));
  });

  settingsTest('a permission refused when asked is told at once', (
    tester,
    app,
  ) async {
    await app.start(
      tester,
      const PreferencesSection(),
      notifications: FakeNotificationPlatform(allowOnRequest: false),
    );
    final l10n = await l10nFor(const Locale('en'));
    expect(find.text(l10n.settingsNotificationsDenied), findsNothing);

    await tapVisible(tester, find.text(l10n.settingsDailyNotification));

    expect(find.text(l10n.settingsNotificationsDenied), findsOneWidget);
  });

  settingsTest('with the permission, or the notifications off, nothing is '
      'told', (tester, app) async {
    await app.start(
      tester,
      const PreferencesSection(),
      notifications: FakeNotificationPlatform(allowed: false),
    );
    final l10n = await l10nFor(const Locale('en'));
    expect(find.text(l10n.settingsNotificationsDenied), findsNothing);
    expect(find.text(l10n.settingsOpenSystemSettings), findsNothing);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      settingsTest('the refused permission at text scale 2 in '
          '${locale.languageCode}, $brightness', (tester, app) async {
        await app.start(
          tester,
          const PreferencesSection(),
          locale: locale,
          scale: 2,
          brightness: brightness,
          settings: enabled,
          notifications: FakeNotificationPlatform(allowed: false),
        );
        final l10n = await l10nFor(locale);
        await tester.ensureVisible(find.text(l10n.settingsOpenSystemSettings));
        await tester.pumpAndSettle();
        expect(find.text(l10n.settingsNotificationsDenied), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      settingsTest('text scale 2 in ${locale.languageCode}, $brightness', (
        tester,
        app,
      ) async {
        await app.start(
          tester,
          const PreferencesSection(),
          locale: locale,
          scale: 2,
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        final l10n = await l10nFor(locale);
        await tester.ensureVisible(find.text(l10n.save));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tapVisible(tester, find.text('Europe/Rome'));
        expect(
          find.byKey(const ValueKey('settings-timezone-search')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
