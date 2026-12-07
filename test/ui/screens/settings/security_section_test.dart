import 'package:comelo/ui/screens/settings/security_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/settings_app.dart';

void main() {
  setUpSettingsTests();

  final security = Uri.parse('https://comeloapp.com/settings/security');

  settingsTest('the password is changed on the website', (tester, app) async {
    await app.start(tester, const SecuritySection());
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, find.text(l10n.settingsChangePassword));

    expect(app.opened, [security]);
  });

  settingsTest('two-factor authentication is managed on the website', (
    tester,
    app,
  ) async {
    await app.start(tester, const SecuritySection());
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, find.text(l10n.settingsTwoFactor).last);

    expect(app.opened, [security]);
    expect(find.text(l10n.settingsOpensInBrowser('comeloapp.com')), findsOne);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      settingsTest('text scale 2 in ${locale.languageCode}, $brightness', (
        tester,
        app,
      ) async {
        await app.start(
          tester,
          const SecuritySection(),
          locale: locale,
          scale: 2,
          brightness: brightness,
        );
        final l10n = await l10nFor(locale);
        await tester.ensureVisible(
          find.text(l10n.settingsOpensInBrowser('comeloapp.com')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
