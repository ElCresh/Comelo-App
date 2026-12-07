import 'package:comelo/ui/screens/settings/account_section.dart';
import 'package:comelo/ui/screens/settings/appearance_section.dart';
import 'package:comelo/ui/screens/settings/preferences_section.dart';
import 'package:comelo/ui/screens/settings/security_section.dart';
import 'package:comelo/ui/screens/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pantry_app.dart';
import '../../../support/settings_app.dart';

void main() {
  setUpSettingsTests();

  Finder note(String section) => find.byKey(ValueKey('settings-note-$section'));

  /// The turns of the notes on the wall.
  final turned = find.byWidgetPredicate(
    (widget) => widget is Transform && widget.transform.storage[1].abs() > 1e-6,
  );

  settingsTest('the bar menu of the pantry opens the settings', (
    tester,
    app,
  ) async {
    await app.start(tester, const SizedBox(), wholeApp: true);
    final l10n = await l10nFor(const Locale('en'));

    await tester.tap(find.byTooltip(l10n.menu));
    await settle(tester);
    expect(find.text(l10n.signOut), findsOneWidget);
    await tester.tap(find.text(l10n.settingsTitle));
    await settle(tester);

    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  settingsTest('each note tells the current value', (tester, app) async {
    await app.start(tester, const SettingsScreen());
    final l10n = await l10nFor(const Locale('en'));

    expect(
      find.text(
        l10n.settingsSignedInAs(pantryAccount.name, pantryAccount.email),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: note('account'), matching: find.text('Andrea')),
      findsOneWidget,
    );
    expect(find.text(l10n.settingsSecuritySummary), findsOneWidget);
    expect(find.text(l10n.settingsDay), findsOneWidget);
    expect(
      find.text(l10n.settingsPreferencesSummaryOff('English')),
      findsOneWidget,
    );
    expect(find.text(l10n.settingsHouseholdsSummary(1, 'Home')), findsOne);
  });

  final sections = <String, Type>{
    'account': AccountSection,
    'security': SecuritySection,
    'appearance': AppearanceSection,
    'preferences': PreferencesSection,
  };
  for (final MapEntry(key: section, value: type) in sections.entries) {
    settingsTest('the $section note opens its section', (tester, app) async {
      await app.start(tester, const SettingsScreen());

      await tapVisible(tester, note(section));

      expect(find.byType(type), findsOneWidget);
    });
  }

  settingsTest('the households note opens the households', (tester, app) async {
    await app.start(tester, const SettingsScreen());
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, note('households'));

    expect(find.byType(SettingsScreen), findsNothing);
    expect(find.text(l10n.settingsHouseholds), findsOneWidget);
  });

  settingsTest('two columns, the households across both', (tester, app) async {
    await app.start(tester, const SettingsScreen());
    expect(
      tester.getCenter(note('account')).dx,
      lessThan(tester.getCenter(note('security')).dx),
    );
    expect(
      tester.getSize(note('households')).width,
      greaterThan(tester.getSize(note('account')).width * 1.5),
    );
  });

  settingsTest('one column without turns with large text', (tester, app) async {
    await app.start(tester, const SettingsScreen(), scale: 2);
    final left = tester.getTopLeft(note('account')).dx;
    for (final section in ['security', 'appearance', 'preferences']) {
      await tester.ensureVisible(note(section));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(note(section)).dx, left);
    }
    for (final section in ['account', 'households']) {
      expect(find.ancestor(of: note(section), matching: turned), findsNothing);
    }
  });

  settingsTest('the language changes at once', (tester, app) async {
    await app.start(tester, const SizedBox(), wholeApp: true);
    final en = await l10nFor(const Locale('en'));
    final it = await l10nFor(const Locale('it'));

    await tester.tap(find.byTooltip(en.menu));
    await settle(tester);
    await tester.tap(find.text(en.settingsTitle));
    await settle(tester);
    await tapVisible(tester, note('preferences'));
    await tapVisible(tester, find.text(en.settingsLanguageItalian));
    await tapVisible(tester, find.text(en.save));

    expect(app.api.replaced.single.locale, 'it');
    expect(find.text(it.settingsPreferences), findsOneWidget);
    expect(find.text(it.save), findsOneWidget);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      settingsTest('text scale 2 in ${locale.languageCode}, $brightness', (
        tester,
        app,
      ) async {
        await app.start(
          tester,
          const SettingsScreen(),
          locale: locale,
          scale: 2,
          brightness: brightness,
        );
        await tester.ensureVisible(note('households'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
