import 'package:comelo_design/comelo_design.dart';
import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/domain/place.dart';
import 'package:comelo/domain/urgency.dart';
import 'package:comelo/l10n/app_localizations.dart';
import '../support/mock_pantry.dart';
import 'package:comelo/ui/screens/use_soon_screen.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/note_pad.dart';
import 'package:comelo/ui/widgets/package_item.dart';
import 'package:comelo/ui/widgets/showcase_shelf.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 5);
  const threshold = 7;
  const longName = 'Passata di pomodoro datterino biologica rustica';

  PantryItem item(String id, String name, String placeId, int? days) =>
      PantryItem(
        id: id,
        productId: 'product-$id',
        itemIds: [id],
        name: name,
        placeId: placeId,
        shape: PackageShape.jar,
        expiry: days == null
            ? null
            : ExpiryDate(DateTime(now.year, now.month, now.day + days)),
      );

  Widget app(
    List<Place> places,
    List<PantryItem> items, {
    double? scale,
    double keyboard = 0,
  }) {
    final screen = UseSoonScreen(
      places: places,
      items: items,
      now: now,
      thresholdDays: threshold,
    );
    return MaterialApp(
      theme: comeloTheme(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('it'),
      builder: scale == null && keyboard == 0
          ? null
          : (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(scale ?? 1),
                // A software keyboard covering the bottom of the screen.
                viewInsets: EdgeInsets.only(bottom: keyboard),
                padding: const EdgeInsets.only(top: 24, bottom: 24),
              ),
              child: child!,
            ),
      home: screen,
    );
  }

  void setSurface(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('shelf shows only showcase items', (tester) async {
    setSurface(tester, const Size(1200, 900));
    final items = [
      item('a', 'Yogurt', 'fridge-kitchen', -1),
      item('b', 'Uova', 'fridge-kitchen', 1),
      item('c', 'Ricotta', 'fridge-kitchen', 5),
      item('d', 'Riso', 'pantry', 200),
      item('e', 'Sale', 'pantry', null),
    ];
    await tester.pumpWidget(app(mockPlaces, items));
    await tester.pumpAndSettle();

    final shown = showcaseItems(items, now: now, thresholdDays: threshold);
    expect(shown, hasLength(3));
    for (final i in shown) {
      expect(
        find.descendant(
          of: find.byType(ShowcaseShelf),
          matching: find.text(i.name),
        ),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: find.byType(ShowcaseShelf),
        matching: find.text('Riso'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(ShowcaseShelf),
        matching: find.text('Sale'),
      ),
      findsNothing,
    );
  });

  testWidgets('empty showcase shows message', (tester) async {
    final items = [
      item('d', 'Riso', 'pantry', 200),
      item('f', 'Pasta', 'pantry', 300),
    ];
    await tester.pumpWidget(app(mockPlaces, items));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ShowcaseShelf),
        matching: find.text('Niente da consumare a breve'),
      ),
      findsOneWidget,
    );
    expect(find.byType(PackageItem), findsNothing);
  });

  testWidgets('pad groups items under each place', (tester) async {
    setSurface(tester, const Size(360, 2400));
    final places = [
      const Place(
        id: 'pantry',
        name: 'Dispensa',
        type: PlaceType.pantry,
        position: 3,
      ),
      const Place(
        id: 'freezer',
        name: 'Freezer',
        type: PlaceType.freezer,
        position: 2,
      ),
      const Place(
        id: 'kitchen',
        name: 'Frigo cucina',
        type: PlaceType.fridge,
        position: 0,
      ),
      const Place(
        id: 'tavern',
        name: 'Frigo taverna',
        type: PlaceType.fridge,
        position: 1,
      ),
    ];
    final items = [
      item('k1', 'Sale', 'kitchen', null),
      item('k2', 'Burro', 'kitchen', 40),
      item('k3', 'acciughe', 'kitchen', 20),
      item('k4', 'Capperi', 'kitchen', 20),
      item('t1', 'Birra', 'tavern', 100),
      item('f1', 'Piselli', 'freezer', 60),
      item('p1', 'Zucchero', 'pantry', null),
      item('p2', 'Riso', 'pantry', 200),
    ];
    await tester.pumpWidget(app(places, items));
    await tester.pumpAndSettle();

    double top(String text) => tester
        .getTopLeft(
          find.descendant(of: find.byType(NotePad), matching: find.text(text)),
        )
        .dy;

    final headers = ['Frigo cucina', 'Frigo taverna', 'Freezer', 'Dispensa'];
    for (var i = 1; i < headers.length; i++) {
      expect(top(headers[i - 1]), lessThan(top(headers[i])));
    }
    // Inside a place: by date (names case-insensitive on ties), undated last.
    final kitchen = ['acciughe', 'Capperi', 'Burro', 'Sale'];
    expect(top('Frigo cucina'), lessThan(top(kitchen.first)));
    for (var i = 1; i < kitchen.length; i++) {
      expect(top(kitchen[i - 1]), lessThan(top(kitchen[i])));
    }
    expect(top('Sale'), lessThan(top('Frigo taverna')));
    expect(top('Birra'), lessThan(top('Freezer')));
    expect(top('Piselli'), lessThan(top('Dispensa')));
    expect(top('Riso'), lessThan(top('Zucchero')));
  });

  testWidgets('tapping a package on the shelf or the pad hands its row', (
    tester,
  ) async {
    setSurface(tester, const Size(360, 3000));
    final items = mockItems(now);
    final tapped = <PantryItem>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: comeloTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: UseSoonScreen(
          places: mockPlaces,
          items: items,
          now: now,
          thresholdDays: threshold,
          onItemTap: tapped.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PackageItem).first);
    await tester.tap(
      find.descendant(
        of: find.byType(NotePad),
        matching: find.text('Riso carnaroli'),
      ),
    );
    await tester.pumpAndSettle();

    expect(tapped, hasLength(2));
    expect(
      showcaseItems(items, now: now, thresholdDays: threshold),
      contains(tapped.first),
    );
    expect(tapped.last.name, 'Riso carnaroli');
  });

  testWidgets('the status strip coming and going keeps the search', (
    tester,
  ) async {
    setSurface(tester, const Size(360, 800));
    final items = [
      item('a', 'Yogurt', 'fridge-kitchen', 1),
      item('b', 'Uova', 'fridge-kitchen', 2),
    ];
    Widget? status;
    late StateSetter setStatus;
    await tester.pumpWidget(
      MaterialApp(
        theme: comeloTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: StatefulBuilder(
          builder: (context, setState) {
            setStatus = setState;
            return UseSoonScreen(
              places: mockPlaces,
              items: items,
              now: now,
              thresholdDays: threshold,
              status: status,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'yog');
    await tester.pumpAndSettle();

    Finder onShelf(String name) => find.descendant(
      of: find.byType(ShowcaseShelf),
      matching: find.text(name),
    );
    void expectSearchKept() {
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, 'yog');
      final editable = tester.state<EditableTextState>(
        find.byType(EditableText),
      );
      expect(editable.widget.focusNode.hasFocus, isTrue);
      expect(onShelf('Yogurt'), findsOneWidget);
      expect(onShelf('Uova'), findsNothing);
    }

    expectSearchKept();
    for (final strip in [
      const SizedBox(key: ValueKey('offline'), height: 48),
      null,
      const SizedBox(key: ValueKey('offline'), height: 48),
    ]) {
      setStatus(() => status = strip);
      await tester.pumpAndSettle();
      expectSearchKept();
    }
  });

  testWidgets('search filters the pad', (tester) async {
    setSurface(tester, const Size(360, 3000));
    final items = mockItems(now);
    await tester.pumpWidget(app(mockPlaces, items));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'latte');
    await tester.pumpAndSettle();

    final pad = find.byType(NotePad);
    var matches = 0;
    for (final i in items) {
      final row = find.descendant(of: pad, matching: find.text(i.name));
      if (i.name.toLowerCase().contains('latte')) {
        matches++;
        expect(row, findsOneWidget, reason: i.name);
      } else {
        expect(row, findsNothing, reason: i.name);
      }
    }
    expect(matches, greaterThanOrEqualTo(3));
  });

  testWidgets('a row shows the brand after the name and search finds it', (
    tester,
  ) async {
    setSurface(tester, const Size(360, 3000));
    final place = mockPlaces.first.id;
    final items = [
      PantryItem(
        id: 'brand-1',
        productId: 'p-1',
        itemIds: const ['brand-1'],
        name: 'Arrosto di suino',
        brand: 'Lidl',
        placeId: place,
        shape: PackageShape.tray,
      ),
      PantryItem(
        id: 'brand-2',
        productId: 'p-2',
        itemIds: const ['brand-2'],
        name: 'Pane',
        placeId: place,
        shape: PackageShape.bag,
      ),
    ];
    await tester.pumpWidget(app(mockPlaces, items));
    await tester.pumpAndSettle();

    final pad = find.byType(NotePad);
    expect(
      find.descendant(of: pad, matching: find.text('Arrosto di suino  Lidl')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: pad, matching: find.text('Pane')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'lidl');
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: pad, matching: find.text('Arrosto di suino  Lidl')),
      findsOneWidget,
    );
    expect(find.descendant(of: pad, matching: find.text('Pane')), findsNothing);
  });

  testWidgets('large text does not overflow', (tester) async {
    setSurface(tester, const Size(360, 780));
    await tester.pumpWidget(app(mockPlaces, mockItems(now), scale: 2.0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  for (final (name, size, scale, keyboard) in [
    ('landscape with keyboard', const Size(780, 360), 1.0, 180.0),
    ('landscape with large text', const Size(780, 360), 2.0, 0.0),
    (
      'small portrait with keyboard and text 1.3',
      const Size(360, 640),
      1.3,
      280.0,
    ),
    (
      'small portrait with keyboard and text 2.0',
      const Size(360, 640),
      2.0,
      280.0,
    ),
  ]) {
    testWidgets('$name does not overflow and keeps search at hand', (
      tester,
    ) async {
      setSurface(tester, size);
      await tester.pumpWidget(
        app(mockPlaces, mockItems(now), scale: scale, keyboard: keyboard),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(NotePad), findsOneWidget);
      final search = find.byType(TextField);
      expect(search, findsOneWidget);
      // With the keyboard up the shelf steps aside for the results.
      expect(
        find.byType(ShowcaseShelf),
        keyboard > 0 ? findsNothing : findsOneWidget,
      );
      bool visible(Rect r) => r.top >= 0 && r.bottom <= size.height - keyboard;
      // With the keyboard up the search field is in view above it; otherwise
      // it may sit below the shelf, one scroll away.
      if (keyboard > 0) expect(visible(tester.getRect(search)), isTrue);
      await tester.ensureVisible(search);
      await tester.pumpAndSettle();
      expect(visible(tester.getRect(search)), isTrue);

      await tester.enterText(search, 'latte');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsOneWidget);
    });
  }

  for (final scale in [1.0, 1.3, 1.5, 2.0]) {
    testWidgets('pad rows span whole ruled lines at text $scale', (
      tester,
    ) async {
      setSurface(tester, const Size(360, 3000));
      final items = mockItems(now);
      await tester.pumpWidget(app(mockPlaces, items, scale: scale));
      await tester.pumpAndSettle();

      final pad = find.byType(NotePad);
      final rows = find.descendant(
        of: pad,
        matching: find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('pad-row-'),
        ),
      );
      expect(rows, findsWidgets);
      for (final element in rows.evaluate()) {
        final height = tester.getSize(find.byWidget(element.widget)).height;
        expect(height % ComeloSizes.padLine, 0, reason: 'row $height');
        expect(height, greaterThanOrEqualTo(ComeloSizes.padLine));
      }
      final dividers = find.descendant(
        of: pad,
        matching: find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('pad-place-'),
        ),
      );
      expect(dividers, findsWidgets);
      for (final element in dividers.evaluate()) {
        final height = tester.getSize(find.byWidget(element.widget)).height;
        expect(height % ComeloSizes.padLine, 0, reason: 'divider $height');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('search clear button has a 40x40 touch target', (tester) async {
    setSurface(tester, const Size(360, 780));
    await tester.pumpWidget(app(mockPlaces, mockItems(now)));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'latte');
    await tester.pumpAndSettle();
    final clear = find.byKey(const ValueKey('search-clear'));
    final size = tester.getSize(clear);
    expect(size.width, greaterThanOrEqualTo(40));
    expect(size.height, greaterThanOrEqualTo(40));

    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(clear, findsNothing);
  });

  testWidgets('long names are ellipsized on labels', (tester) async {
    setSurface(tester, const Size(360, 780));
    final items = mockItems(now);
    expect(items.map((i) => i.name), contains(longName));
    await tester.pumpWidget(app(mockPlaces, items));
    await tester.pumpAndSettle();

    final label = find.descendant(
      of: find.byType(PackageItem),
      matching: find.text(longName),
    );
    await tester.scrollUntilVisible(
      label,
      200,
      scrollable: find.descendant(
        of: find.byType(ShowcaseShelf),
        matching: find.byType(Scrollable),
      ),
    );
    final text = tester.widget<Text>(label);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.maxLines, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('labels never go below 12 points', (tester) async {
    setSurface(tester, const Size(1600, 900));
    await tester.pumpWidget(app(mockPlaces, mockItems(now)));
    await tester.pumpAndSettle();

    final texts = find.descendant(
      of: find.byType(PackageItem),
      matching: find.byType(Text),
    );
    expect(texts, findsWidgets);
    for (final text in tester.widgetList<Text>(texts)) {
      expect(text.style?.fontSize, isNotNull, reason: text.data);
      expect(text.style!.fontSize, greaterThanOrEqualTo(12), reason: text.data);
    }
  });
}
