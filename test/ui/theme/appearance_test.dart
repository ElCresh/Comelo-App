import 'package:comelo/data/account_models.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/home_screen.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/paper_sheet.dart';
import 'package:comelo/ui/widgets/textured_surface.dart';
import 'package:comelo_design/comelo_design.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../../support/pantry_app.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

final fridge = id(1);
final freezer = id(2);
final pantry = id(3);

ItemRow item(int n, int productId, String placeId, String expiry) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: placeId,
  count: 1,
  expiryDate: expiry,
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: false,
  createdAt: '2026-12-01T08:00:${n.toString().padLeft(2, '0')}Z',
);

ProductRow product(int n, String name) => ProductRow(
  id: id(n),
  barcode: null,
  name: name,
  brand: null,
  packageDescription: null,
  shape: null,
  resolvedShape: 'jar',
  typicalShelfLifeDays: null,
  openedShelfLifeDays: null,
);

/// One product in each kind of place, due at each urgency.
final state = SyncState(
  places: [
    PlaceRow(id: fridge, name: 'Fridge', type: 'fridge', position: 0),
    PlaceRow(id: freezer, name: 'Freezer', type: 'freezer', position: 1),
    PlaceRow(id: pantry, name: 'Pantry', type: 'pantry', position: 2),
  ],
  products: [product(10, 'Yogurt'), product(11, 'Peas'), product(12, 'Rice')],
  items: [
    item(20, 10, fridge, '2026-12-08'),
    item(21, 11, freezer, '2026-12-10'),
    item(22, 12, pantry, '2027-03-01'),
  ],
);

AppSettings withAppearance(String appearance) => AppSettings(
  locale: pantrySettings.locale,
  timezone: pantrySettings.timezone,
  showcaseThresholdDays: pantrySettings.showcaseThresholdDays,
  notificationsEnabled: pantrySettings.notificationsEnabled,
  notificationTime: pantrySettings.notificationTime,
  notificationScope: pantrySettings.notificationScope,
  appearance: appearance,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);

  late PantryApp app;

  void testApp(String description, WidgetTesterCallback body) {
    testWidgets(description, (tester) async {
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      tester.platformDispatcher.localeTestValue = const Locale('en', 'GB');
      app = PantryApp();
      await body(tester);
      await app.stop(tester);
    });
  }

  /// The colour of the paper of the item sheet.
  Color sheetPaper(WidgetTester tester) => tester
      .widget<TexturedSurface>(
        find
            .descendant(
              of: find.byType(PaperSheet),
              matching: find.byType(TexturedSurface),
            )
            .first,
      )
      .top;

  Future<void> openYogurt(WidgetTester tester) async {
    await tester.tap(find.byKey(ValueKey('pad-row-${id(20)}')));
    await settle(tester);
    expect(find.byType(ItemSheet), findsOneWidget);
  }

  testApp('automatic follows the phone while the app is open', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await app.start(
      tester,
      state,
      settings: withAppearance('system'),
      wholeApp: true,
    );
    await openYogurt(tester);
    expect(sheetPaper(tester), ComeloColors.paper);
    final home = tester.state(find.byType(HomeScreen));

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();

    expect(sheetPaper(tester), ComeloEveningColors.paper);
    // The same screen and sheet, not a new app.
    expect(tester.state(find.byType(HomeScreen)), same(home));
    expect(find.byType(ItemSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testApp('day stays day on a dark phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await app.start(
      tester,
      state,
      settings: withAppearance('light'),
      wholeApp: true,
    );
    await openYogurt(tester);
    expect(sheetPaper(tester), ComeloColors.paper);
  });

  testApp('evening stays evening on a light phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await app.start(
      tester,
      state,
      settings: withAppearance('dark'),
      wholeApp: true,
    );
    await openYogurt(tester);
    expect(sheetPaper(tester), ComeloEveningColors.paper);
  });

  testApp('the evening veils wood and wall but not paper', (tester) async {
    await app.start(tester, state, brightness: Brightness.dark);
    // The plain colours laid inside each material, by texture.
    final laid = <String, Set<Color>>{};
    for (final element in find.byType(DecoratedBox).evaluate()) {
      final box = element.widget as DecoratedBox;
      final surface = element.findAncestorWidgetOfExactType<TexturedSurface>();
      if (surface == null) continue;
      if (box.decoration case BoxDecoration(:final color?)) {
        (laid[surface.texture] ??= {}).add(color);
      }
    }
    expect(laid['wood-dark'], contains(ComeloEveningColors.woodVeil));
    expect(laid['wood-light'], contains(ComeloEveningColors.woodVeil));
    expect(laid['wall'], contains(ComeloEveningColors.wallVeil));
    for (final texture in ['paper', 'frost']) {
      expect(
        laid[texture] ?? {},
        isNot(contains(ComeloEveningColors.woodVeil)),
      );
      expect(
        laid[texture] ?? {},
        isNot(contains(ComeloEveningColors.wallVeil)),
      );
    }
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is TexturedSurface &&
            w.texture == 'paper' &&
            w.top == ComeloEveningColors.paper,
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    testApp('the evening home bears text scale 2 in ${locale.languageCode}', (
      tester,
    ) async {
      await app.start(
        tester,
        state,
        locale: locale,
        scale: 2,
        brightness: Brightness.dark,
      );
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      final l10n = await AppLocalizations.delegate.load(locale);
      await openYogurt(tester);
      expect(tester.takeException(), isNull);
      // At this scale the sheet fills the screen: it closes with Back.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(ItemSheet), findsNothing);

      await tester.tap(find.byTooltip(l10n.menu));
      await settle(tester);
      expect(find.text(l10n.signOut), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
