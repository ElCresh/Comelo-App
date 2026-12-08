import 'package:comelo/account/session.dart';
import 'package:comelo/api/api_error.dart';
import 'package:comelo/providers.dart';
import 'package:comelo/ui/screens/settings/account_section.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pantry_app.dart';
import '../../../support/settings_app.dart';
import '../../theme/comelo_palette_test.dart' show contrast;

void main() {
  setUpSettingsTests();

  final name = find.byKey(const ValueKey('settings-name'));
  final email = find.byKey(const ValueKey('settings-email'));

  String textOf(WidgetTester tester, Finder field) => tester
      .widget<TextField>(
        find.descendant(of: field, matching: find.byType(TextField)),
      )
      .controller!
      .text;

  settingsTest('saves the name and the email', (tester, app) async {
    await app.start(tester, const AccountSection());
    final l10n = await l10nFor(const Locale('en'));
    expect(textOf(tester, name), pantryAccount.name);
    expect(textOf(tester, email), pantryAccount.email);

    await tester.enterText(
      find.descendant(of: name, matching: find.byType(TextField)),
      'Lucia',
    );
    await tapVisible(tester, find.text(l10n.save));

    expect(app.api.updates.single, (name: 'Lucia', email: pantryAccount.email));
    expect(find.text(l10n.settingsSaved), findsOneWidget);
    expect((await app.storedAccount(tester))!.name, 'Lucia');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(AccountSection)),
    );
    expect(
      (container.read(sessionProvider) as SignedInState).account.name,
      'Lucia',
    );
  });

  settingsTest('offline the fields keep what was written', (tester, app) async {
    await app.start(tester, const AccountSection());
    final l10n = await l10nFor(const Locale('en'));
    app.api.failure = const NetworkFailure();

    await tester.enterText(
      find.descendant(of: email, matching: find.byType(TextField)),
      'new@b.it',
    );
    await tapVisible(tester, find.text(l10n.save));

    expect(find.text(l10n.settingsOffline), findsOneWidget);
    expect(textOf(tester, email), 'new@b.it');
    expect((await app.storedAccount(tester))!.email, pantryAccount.email);
  });

  settingsTest('a refused email shows under its field, never the text of '
      'the server', (tester, app) async {
    await app.start(tester, const AccountSection());
    final l10n = await l10nFor(const Locale('en'));
    app.api.failure = const ValidationFailure(null, {
      'email': ['The email has already been taken.'],
    });

    await tapVisible(tester, find.text(l10n.save));

    expect(find.text(l10n.settingsErrorEmail), findsOneWidget);
    expect(find.text('The email has already been taken.'), findsNothing);
  });

  settingsTest('deleting the account opens the page of the website', (
    tester,
    app,
  ) async {
    await app.start(tester, const AccountSection());
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, find.text(l10n.settingsDeleteAccount).last);

    expect(app.opened, [Uri.parse('https://comeloapp.com/settings/account')]);
  });

  settingsTest('the privacy entry opens the privacy policy', (
    tester,
    app,
  ) async {
    await app.start(tester, const AccountSection());
    final l10n = await l10nFor(const Locale('en'));

    await tapVisible(tester, find.text(l10n.settingsPrivacyPolicy));

    expect(app.opened, [Uri.parse('https://comeloapp.com/privacy')]);
  });

  test('the cream lettering of the danger button is AA', () {
    for (final palette in [ComeloPalette.day, ComeloPalette.evening]) {
      for (final red in [dangerButtonTop, dangerButtonBottom]) {
        expect(
          contrast(ComeloColors.cream, red(palette)),
          greaterThanOrEqualTo(4.5),
        );
      }
    }
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    for (final brightness in Brightness.values) {
      settingsTest('text scale 2 in ${locale.languageCode}, $brightness', (
        tester,
        app,
      ) async {
        await app.start(
          tester,
          const AccountSection(),
          locale: locale,
          scale: 2,
          brightness: brightness,
        );
        final l10n = await l10nFor(locale);
        await tester.ensureVisible(find.text(l10n.settingsDeleteAccount).last);
        await tester.ensureVisible(find.text(l10n.settingsPrivacyPolicy));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
