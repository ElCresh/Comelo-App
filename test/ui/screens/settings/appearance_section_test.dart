import 'package:comelo/api/api_error.dart';
import 'package:comelo/ui/screens/settings/appearance_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pantry_app.dart';
import '../../../support/settings_app.dart';

void main() {
  setUpSettingsTests();

  settingsTest('evening is saved at the tap, and the app turns to evening', (
    tester,
    app,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await app.start(tester, const SizedBox(), wholeApp: true);
    final l10n = await l10nFor(const Locale('en'));

    await tester.tap(find.byTooltip(l10n.menu));
    await settle(tester);
    await tester.tap(find.text(l10n.settingsTitle));
    await settle(tester);
    await tapVisible(tester, find.text(l10n.settingsAppearance));
    expect(
      Theme.of(tester.element(find.byType(AppearanceSection))).brightness,
      Brightness.light,
    );

    await tapVisible(tester, find.text(l10n.settingsEvening));

    expect(app.api.replaced.single.appearance, 'dark');
    expect((await app.storedSettings(tester))!.appearance, 'dark');
    expect(
      Theme.of(tester.element(find.byType(AppearanceSection))).brightness,
      Brightness.dark,
    );
  });

  settingsTest('offline the choice stays as it was', (tester, app) async {
    await app.start(tester, const AppearanceSection());
    final l10n = await l10nFor(const Locale('en'));
    app.api.failure = const NetworkFailure();

    await tapVisible(tester, find.text(l10n.settingsAutomatic));

    expect(find.text(l10n.settingsOffline), findsOneWidget);
    expect((await app.storedSettings(tester))!.appearance, 'light');
    expect(
      tester.getSemantics(find.byKey(const ValueKey('appearance-light'))),
      isSemantics(isChecked: true),
    );
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      settingsTest('text scale 2 in ${locale.languageCode}, $brightness', (
        tester,
        app,
      ) async {
        await app.start(
          tester,
          const AppearanceSection(),
          locale: locale,
          scale: 2,
          brightness: brightness,
          settings: pantrySettings.copyWith(
            appearance: brightness == Brightness.dark ? 'dark' : 'light',
          ),
        );
        final l10n = await l10nFor(locale);
        await tester.ensureVisible(find.text(l10n.settingsAppearanceLead));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
