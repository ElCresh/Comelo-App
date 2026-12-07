import 'package:comelo/providers.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:comelo/ui/screens/add/add_item_form.dart';
import 'package:comelo/ui/screens/add/add_product_screen.dart';
import 'package:comelo/ui/screens/add/scanner_screen.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:comelo/ui/widgets/note_field.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../support/fake_lookup.dart';
import '../support/pantry_app.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const newBarcode = '4006381333931';
const storeBarcode = '2012345000017';

SyncState state() => SyncState(
  places: [PlaceRow(id: id(1), name: 'Fridge', type: 'fridge', position: 0)],
  products: [
    ProductRow(
      id: id(10),
      barcode: null,
      name: 'Coffee',
      brand: 'Lavazza',
      packageDescription: null,
      shape: null,
      resolvedShape: 'bag',
      typicalShelfLifeDays: null,
      openedShelfLifeDays: null,
    ),
  ],
  items: const [],
);

/// The camera as the tests want it: codes and problems arrive on demand.
class FakeBarcodeSource implements BarcodeSource {
  static const previewKey = ValueKey('fake-camera');

  ValueChanged<ScannedCode>? _onRead;
  ValueChanged<ScanProblem>? _onProblem;
  int torchToggles = 0;
  bool disposed = false;

  @override
  Widget preview({
    required ValueChanged<ScannedCode> onRead,
    required ValueChanged<ScanProblem> onProblem,
  }) {
    _onRead = onRead;
    _onProblem = onProblem;
    return const ColoredBox(key: previewKey, color: Color(0xFF333333));
  }

  void read(String value, [ScannedFormat format = ScannedFormat.ean13]) =>
      _onRead!(ScannedCode(value, format));

  void fail(ScanProblem problem) => _onProblem!(problem);

  @override
  Future<void> toggleTorch() async => torchToggles++;

  @override
  Future<void> dispose() async => disposed = true;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(tz.initializeTimeZones);

  late PantryApp app;
  late FakeLookup lookup;
  late FakeBarcodeSource camera;

  Future<void> start(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    double scale = 1,
  }) async {
    // The order of numeric dates follows the device, not the app language.
    tester.platformDispatcher.localeTestValue = const Locale('en', 'GB');
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    app = PantryApp();
    lookup = FakeLookup();
    camera = FakeBarcodeSource();
    await app.start(
      tester,
      state(),
      locale: locale,
      scale: scale,
      overrides: [
        productLookupApiProvider.overrideWithValue(lookup),
        barcodeSourceProvider.overrideWithValue(() => camera),
      ],
    );
  }

  void testScan(String description, WidgetTesterCallback body) {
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

  Finder button(String label) => find.widgetWithText(ComeloRaisedButton, label);

  Finder onAddPage(Finder finder) =>
      find.descendant(of: find.byType(AddProductScreen), matching: finder);

  /// From the pantry to the add page, then to the scanner.
  Future<void> openScanner(WidgetTester tester) async {
    await tapAndSettle(tester, find.byKey(const ValueKey('pad-add')));
    await tapAndSettle(tester, find.byKey(const ValueKey('add-scan')));
    expect(find.byType(ScannerScreen), findsOneWidget);
  }

  String searchText(WidgetTester tester) => tester
      .widget<TextField>(onAddPage(find.byType(TextField)))
      .controller!
      .text;

  testScan('a code read closes the scanner and looks it up on the add page', (
    tester,
  ) async {
    await start(tester);
    await openScanner(tester);
    expect(find.text('Frame the barcode'), findsOneWidget);
    expect(find.byKey(FakeBarcodeSource.previewKey), findsOneWidget);

    camera.read(newBarcode);
    await tester.pump();
    expect(find.text('Code read'), findsOneWidget);
    expect(find.text(newBarcode), findsOneWidget);

    await settle(tester);
    expect(find.byType(ScannerScreen), findsNothing);
    expect(find.byType(AddProductScreen), findsOneWidget);
    expect(searchText(tester), newBarcode);
    expect(lookup.barcodeCalls, [newBarcode]);
    expect(
      find.text('Open Food Facts does not know this barcode.'),
      findsOneWidget,
    );
    expect(camera.disposed, isTrue);
  });

  testScan('Review Focus 3: an in-store code is not looked up; the product is '
      'proposed by hand, without the code', (tester) async {
    await start(tester);
    await openScanner(tester);
    camera.read(storeBarcode);
    await settle(tester);

    expect(find.byType(ScannerScreen), findsNothing);
    expect(lookup.barcodeCalls, isEmpty);
    expect(
      find.text('This is a store code: it does not identify a product.'),
      findsOneWidget,
    );

    await tapAndSettle(tester, button('+ New product by hand'));
    expect(find.byType(AddItemForm), findsOneWidget);
    expect(find.textContaining('Barcode'), findsNothing);
    final name = find.descendant(
      of: find.widgetWithText(NoteField, 'Name'),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(name).controller!.text, isEmpty);
    expect(lookup.barcodeCalls, isEmpty);
  });

  testScan('camera denied: a message and the button to type the code, no '
      'black screen', (tester) async {
    await start(tester);
    await openScanner(tester);
    camera.fail(ScanProblem.denied);
    await tester.pumpAndSettle();

    expect(find.byKey(FakeBarcodeSource.previewKey), findsNothing);
    expect(find.byKey(const ValueKey('scanner-camera')), findsNothing);
    expect(
      find.text(
        'Comelo cannot use the camera. Allow it in the phone settings, '
        'or type the code by hand.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('scanner-torch')), findsNothing);

    await tapAndSettle(tester, button('Type the code by hand'));
    expect(find.byType(ScannerScreen), findsNothing);
    expect(find.byType(AddProductScreen), findsOneWidget);
    expect(searchText(tester), isEmpty);
    expect(lookup.barcodeCalls, isEmpty);
  });

  testScan('a camera that does not start says so, with the same button', (
    tester,
  ) async {
    await start(tester);
    await openScanner(tester);
    camera.fail(ScanProblem.unavailable);
    await tester.pumpAndSettle();

    expect(find.byKey(FakeBarcodeSource.previewKey), findsNothing);
    expect(
      find.text('The camera cannot be used right now. Type the code by hand.'),
      findsOneWidget,
    );
    expect(button('Type the code by hand'), findsOneWidget);
  });

  testScan('the same code read many times opens one add page', (tester) async {
    await start(tester);
    await openScanner(tester);
    camera.read(newBarcode);
    camera.read(newBarcode);
    await tester.pump(const Duration(milliseconds: 100));
    camera.read(newBarcode);
    camera.read('5201054017036');
    await settle(tester);

    expect(find.byType(ScannerScreen), findsNothing);
    expect(find.byType(AddProductScreen), findsOneWidget);
    expect(searchText(tester), newBarcode);
    expect(lookup.barcodeCalls, [newBarcode]);
  });

  testScan('only EAN-8, EAN-13 and UPC-A codes are taken', (tester) async {
    await start(tester);
    await openScanner(tester);
    camera.read('https://example.org', ScannedFormat.other);
    camera.read('12345', ScannedFormat.ean13);
    await settle(tester);
    expect(find.byType(ScannerScreen), findsOneWidget);

    camera.read('036000291452', ScannedFormat.upcA);
    await settle(tester);
    expect(find.byType(ScannerScreen), findsNothing);
    expect(searchText(tester), '036000291452');
    expect(lookup.barcodeCalls, ['0036000291452']);
  });

  testScan('the torch is switched from the bar', (tester) async {
    await start(tester);
    await openScanner(tester);
    await tapAndSettle(tester, find.byKey(const ValueKey('scanner-torch')));
    expect(camera.torchToggles, 1);
  });

  final leaveWays = <String, Future<void> Function(WidgetTester)>{
    'the close button': (tester) => tester.tap(find.byTooltip('Close')),
    'the by-hand button': (tester) =>
        tester.tap(button('Type the code by hand')),
    'system back': (tester) async {
      await tester.binding.handlePopRoute();
    },
  };
  for (final MapEntry(key: way, value: leave) in leaveWays.entries) {
    testScan('leaving by $way while the code read shows keeps the add page', (
      tester,
    ) async {
      await start(tester);
      await openScanner(tester);
      camera.read(newBarcode);
      await tester.pump(const Duration(milliseconds: 200));
      await leave(tester);
      await settle(tester);

      expect(find.byType(ScannerScreen), findsNothing);
      expect(find.byType(AddProductScreen), findsOneWidget);
      expect(searchText(tester), isEmpty);
      expect(lookup.barcodeCalls, isEmpty);
    });
  }

  testScan('closing the scanner goes back to the add page as it was', (
    tester,
  ) async {
    await start(tester);
    await openScanner(tester);
    await tapAndSettle(tester, find.byTooltip('Close'));

    expect(find.byType(ScannerScreen), findsNothing);
    expect(find.byType(AddProductScreen), findsOneWidget);
    expect(lookup.barcodeCalls, isEmpty);
    expect(camera.disposed, isTrue);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    final it = locale.languageCode == 'it';
    testScan('no overflow at text 2.0 in ${locale.languageCode}', (
      tester,
    ) async {
      await start(tester, locale: locale, scale: 2);
      await tapAndSettle(tester, find.byKey(const ValueKey('pad-add')));
      expect(tester.takeException(), isNull);
      await tapAndSettle(tester, find.byKey(const ValueKey('add-scan')));
      expect(
        find.text(it ? 'Inquadra il codice a barre' : 'Frame the barcode'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      camera.read(newBarcode);
      await tester.pump();
      expect(find.text(it ? 'Codice letto' : 'Code read'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await settle(tester);

      await tapAndSettle(tester, find.byKey(const ValueKey('add-scan')));
      camera.fail(ScanProblem.denied);
      await tester.pumpAndSettle();
      expect(
        button(it ? 'Scrivi il codice a mano' : 'Type the code by hand'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
