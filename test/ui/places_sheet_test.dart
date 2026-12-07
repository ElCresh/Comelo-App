import 'package:comelo/api/api_error.dart';
import 'package:comelo/data/pantry_store.dart';
import 'package:comelo/domain/place.dart';
import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/sync/engine/sync_api.dart';
import 'package:comelo/sync/engine/sync_engine.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/places_sheet.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/note_field.dart';
import 'package:comelo/ui/widgets/note_pad.dart';
import 'package:comelo/ui/widgets/place_tag.dart';
import 'package:comelo_design/comelo_design.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../support/pantry_app.dart';
import '../sync/engine/fake_server.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const home = pantryHome;

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

final fridge = id(1);
final freezer = id(2);
final pantry = id(3);
final cellar = id(4);

ItemRow item(int n, int productId, String placeId) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: placeId,
  count: 1,
  expiryDate: '2026-12-20',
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

/// Three places with products in them and, with [withCellar], an empty
/// cellar at the end.
SyncState state({bool withCellar = false}) => SyncState(
  places: [
    PlaceRow(id: fridge, name: 'Fridge', type: 'fridge', position: 0),
    PlaceRow(id: freezer, name: 'Freezer', type: 'freezer', position: 1),
    PlaceRow(id: pantry, name: 'Pantry', type: 'pantry', position: 2),
    if (withCellar)
      PlaceRow(id: cellar, name: 'Cellar', type: 'other', position: 3),
  ],
  products: [product(10, 'Yogurt'), product(11, 'Peas'), product(12, 'Rice')],
  items: [item(20, 10, fridge), item(21, 11, freezer), item(22, 12, pantry)],
);

/// A sync server that can be cut off; it starts offline.
class SwitchableServer implements SyncApi {
  SwitchableServer(this.server);

  final FakeSyncServer server;
  bool online = false;

  @override
  Future<({SyncState state, int cursor})> snapshot(String householdId) {
    if (!online) throw const NetworkFailure();
    return server.snapshot(householdId);
  }

  @override
  Future<
    ({List<OperationOutcome> results, SyncChangesData changes, int cursor})
  >
  sync(String householdId, int cursor, List<PendingOperation> operations) {
    if (!online) throw const NetworkFailure();
    return server.sync(householdId, cursor, operations);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);

  late PantryApp app;
  late FakeSyncServer server;
  late SwitchableServer api;
  late SyncEngine engine;

  Future<void> start(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double scale = 1,
    Size size = const Size(390, 844),
    bool withCellar = false,
  }) async {
    tester.platformDispatcher.localeTestValue = const Locale('en', 'GB');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final initial = state(withCellar: withCellar);
    server = FakeSyncServer(initial);
    api = SwitchableServer(server);
    app = PantryApp();
    await app.start(
      tester,
      initial,
      locale: locale,
      scale: scale,
      size: size,
      engine: (store) => engine = SyncEngine(store: store, api: api),
    );
  }

  void testPlaces(String description, WidgetTesterCallback body) {
    testWidgets(description, (tester) async {
      await body(tester);
      await app.stop(tester);
    });
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle(tester);
  }

  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(PlacesSheet), matching: finder);

  Finder onPad(Finder finder) =>
      find.descendant(of: find.byType(NotePad), matching: finder);

  Finder button(String label) =>
      inSheet(find.widgetWithText(ComeloRaisedButton, label));

  Finder nameField() => inSheet(
    find.descendant(
      of: find.byType(NoteField),
      matching: find.byType(TextField),
    ),
  );

  Future<void> openSheet(WidgetTester tester, [String? placeId]) =>
      tapAndSettle(
        tester,
        find.byKey(ValueKey('pad-place-${placeId ?? fridge}')),
      );

  Future<void> typeName(WidgetTester tester, String text) async {
    await tester.ensureVisible(nameField());
    await tester.pumpAndSettle();
    await tester.enterText(nameField(), text);
    await tester.pump();
  }

  Future<void> edit(WidgetTester tester, String placeId) =>
      tapAndSettle(tester, find.byKey(ValueKey('places-edit-$placeId')));

  /// The places on the pad, top to bottom.
  List<String> padOrder(WidgetTester tester) {
    final names = ['Fridge', 'Freezer', 'Pantry', 'Cellar', 'Cantina'];
    final shown = [
      for (final name in names)
        if (onPad(find.text(name)).evaluate().isNotEmpty) name,
    ];
    return shown..sort(
      (a, b) => tester
          .getTopLeft(onPad(find.text(a)))
          .dy
          .compareTo(tester.getTopLeft(onPad(find.text(b))).dy),
    );
  }

  testPlaces('a tap on a place divider of the pad opens the places', (
    tester,
  ) async {
    await start(tester);
    await openSheet(tester, freezer);

    expect(find.byType(PlacesSheet), findsOneWidget);
    expect(inSheet(find.text('Places')), findsOneWidget);
    for (final name in ['Fridge', 'Freezer', 'Pantry']) {
      expect(inSheet(find.text(name)), findsOneWidget);
    }
    expect(inSheet(find.text('1 product')), findsNWidgets(3));
  });

  testPlaces('a new place is created after the last one and shows at once, '
      'offline', (tester) async {
    await start(tester);
    await openSheet(tester);
    await tapAndSettle(tester, button('+ New place'));
    await typeName(tester, 'Cantina');
    await tapAndSettle(tester, find.byKey(const ValueKey('place-type-other')));
    await tapAndSettle(tester, button('Save'));

    final ops = await app.queued(tester);
    expect(ops.single.type, 'place.create');
    expect(ops.single.data['name'], 'Cantina');
    expect(ops.single.data['type'], 'other');
    expect(ops.single.data['position'], 3);
    expect(ops.single.data['place_id'], matches(_uuid));
    expect(ops.single.id, matches(_uuid));

    expect(inSheet(find.text('Cantina')), findsOneWidget);
    expect(onPad(find.text('Cantina')), findsOneWidget);
    expect(padOrder(tester), ['Fridge', 'Freezer', 'Pantry', 'Cantina']);
  });

  testPlaces('renaming sends only the name', (tester) async {
    await start(tester);
    await openSheet(tester);
    await edit(tester, fridge);
    expect(tester.widget<TextField>(nameField()).controller!.text, 'Fridge');
    await typeName(tester, 'Kitchen fridge');
    await tapAndSettle(tester, button('Save'));

    final ops = await app.queued(tester);
    expect(ops.single.type, 'place.update');
    expect(ops.single.data, {'place_id': fridge, 'name': 'Kitchen fridge'});
    expect(onPad(find.text('Kitchen fridge')), findsOneWidget);
  });

  testPlaces('an empty name or one over 100 characters is refused on the '
      'field, 100 is not', (tester) async {
    await start(tester);
    await openSheet(tester);
    await edit(tester, fridge);

    await typeName(tester, '   ');
    await tapAndSettle(tester, button('Save'));
    expect(inSheet(find.text('Enter a name.')), findsOneWidget);
    expect(await app.queued(tester), isEmpty);

    await typeName(tester, 'f' * 101);
    await tapAndSettle(tester, button('Save'));
    expect(inSheet(find.text('Too long.')), findsOneWidget);
    expect(await app.queued(tester), isEmpty);

    await typeName(tester, 'f' * 100);
    await tapAndSettle(tester, button('Save'));
    final ops = await app.queued(tester);
    expect(ops.single.data, {'place_id': fridge, 'name': 'f' * 100});
  });

  testPlaces('a new place with no name is refused on the field', (
    tester,
  ) async {
    await start(tester);
    await openSheet(tester);
    await tapAndSettle(tester, button('+ New place'));
    await tapAndSettle(tester, button('Save'));

    expect(inSheet(find.text('Enter a name.')), findsOneWidget);
    expect(await app.queued(tester), isEmpty);
  });

  testPlaces('dragging the third place to the top updates every place whose '
      'position changes, and the pad follows at once', (tester) async {
    await start(tester);
    await openSheet(tester);

    final handle = find.byKey(ValueKey('places-handle-$pantry'));
    final top = tester.getCenter(find.byKey(ValueKey('places-handle-$fridge')));
    final from = tester.getCenter(handle);
    final gesture = await tester.startGesture(from);
    await tester.pump();
    // Past the top of the first place.
    final step = (top.dy - from.dy - 40) / 10;
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, step));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await settle(tester);

    final ops = await app.queued(tester);
    expect({for (final op in ops) op.type}, {'place.update'});
    expect(
      {for (final op in ops) op.data['place_id']: op.data},
      {
        pantry: {'place_id': pantry, 'position': 0},
        fridge: {'place_id': fridge, 'position': 1},
        freezer: {'place_id': freezer, 'position': 2},
      },
    );
    expect(padOrder(tester), ['Pantry', 'Fridge', 'Freezer']);
    final ys = [
      for (final p in [pantry, fridge, freezer])
        tester.getTopLeft(find.byKey(ValueKey('places-row-$p'))).dy,
    ];
    expect(ys, orderedEquals([...ys]..sort()));
  });

  testPlaces('Delete shows only for a place empty in the shown state', (
    tester,
  ) async {
    await start(tester, withCellar: true);
    await openSheet(tester);
    await edit(tester, fridge);
    expect(find.byKey(const ValueKey('place-delete')), findsNothing);

    await edit(tester, cellar);
    expect(find.byKey(const ValueKey('place-delete')), findsOneWidget);
    expect(
      inSheet(
        find.text(
          'Only an empty place can be deleted: Cellar has no products.',
        ),
      ),
      findsOneWidget,
    );
  });

  testPlaces('a delete the server refuses as place_not_empty brings the place '
      'back and tells why', (tester) async {
    await start(tester, withCellar: true);
    // Another device put something in the cellar; this phone has not
    // heard of it yet.
    server.applyFromElsewhere([
      PendingOperation(
        id: id(90),
        type: 'item.add',
        occurredAt: '2026-12-07T08:30:00.000Z',
        data: {
          'item_id': id(30),
          'product_id': id(12),
          'place_id': cellar,
          'count': 1,
        },
      ),
    ]);
    await openSheet(tester);
    await edit(tester, cellar);
    await tapAndSettle(tester, find.byKey(const ValueKey('place-delete')));

    final ops = await app.queued(tester);
    expect(ops.single.type, 'place.delete');
    expect(ops.single.data, {'place_id': cellar});
    expect(onPad(find.text('Cellar')), findsNothing);
    expect(inSheet(find.text('Cellar')), findsNothing);

    api.online = true;
    await tester.runAsync(() => engine.syncHousehold(home));
    await settle(tester);

    expect(server.results.last.single.reason, 'place_not_empty');
    expect(onPad(find.text('Cellar')), findsOneWidget);
    expect(inSheet(find.text('Cellar')), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text('This place still has products: move or use them first.'),
      findsOneWidget,
    );
  });

  testWidgets('"Other" is plain cardboard, told apart from the fridge', (
    tester,
  ) async {
    List<Color> gradientOf(PlaceType type) =>
        placeLabelGradient(ComeloPalette.day, type)!;

    expect(gradientOf(PlaceType.fridge), [
      ComeloColors.label,
      Color.lerp(ComeloColors.label, ComeloColors.labelBorder, 0.45),
    ]);
    expect(gradientOf(PlaceType.other), [
      Color.lerp(ComeloColors.packageBox, ComeloColors.label, 0.35),
      ComeloColors.packageBox,
    ]);
    expect(
      placeEdge(ComeloPalette.day, PlaceType.fridge),
      ComeloColors.labelBorder,
    );
    expect(
      placeEdge(ComeloPalette.day, PlaceType.other),
      Color.lerp(ComeloColors.packageBox, ComeloColors.shelfEdgeDark, 0.3),
    );
    expect(
      placeTextColor(ComeloPalette.day, PlaceType.other),
      ComeloColors.ink,
    );

    List<Color> drawn(Finder of) => [
      for (final box in tester.widgetList<DecoratedBox>(
        find.descendant(of: of, matching: find.byType(DecoratedBox)),
      ))
        if ((box.decoration as BoxDecoration?)?.gradient
            case final LinearGradient g)
          ...g.colors,
    ];

    const places = [
      Place(id: 'f', name: 'Fridge', type: PlaceType.fridge, position: 0),
      Place(id: 'o', name: 'Cellar', type: PlaceType.other, position: 1),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: comeloTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              for (final p in places)
                PlaceTag(key: ValueKey('tag-${p.id}'), place: p, onTap: null),
              Expanded(
                child: NotePad(
                  places: places,
                  items: const [],
                  now: DateTime(2026, 12, 7),
                  thresholdDays: 5,
                  onItemTap: (_) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );

    for (final (key, type) in [
      ('tag-f', PlaceType.fridge),
      ('tag-o', PlaceType.other),
      ('pad-place-f', PlaceType.fridge),
      ('pad-place-o', PlaceType.other),
    ]) {
      expect(drawn(find.byKey(ValueKey(key))), gradientOf(type), reason: key);
    }
    expect(
      gradientOf(PlaceType.other),
      isNot(equals(gradientOf(PlaceType.fridge))),
    );
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    testPlaces('no overflow at text 2.0 in ${locale.languageCode}', (
      tester,
    ) async {
      await start(
        tester,
        locale: locale,
        scale: 2,
        size: const Size(360, 640),
        withCellar: true,
      );
      final it = locale.languageCode == 'it';
      await openSheet(tester);
      expect(find.byType(PlacesSheet), findsOneWidget);
      expect(tester.takeException(), isNull);

      await edit(tester, cellar);
      expect(find.byKey(const ValueKey('place-delete')), findsOneWidget);
      await tester.drag(find.byType(PlacesSheet), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tapAndSettle(tester, button(it ? '+ Nuovo posto' : '+ New place'));
      await tester.drag(find.byType(PlacesSheet), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
