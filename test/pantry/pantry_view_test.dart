import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/domain/place.dart';
import 'package:comelo/pantry/pantry_view.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz;

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

PlaceRow place(int n, String name, int position, {String type = 'fridge'}) =>
    PlaceRow(id: id(n), name: name, type: type, position: position);

ProductRow product(
  int n,
  String? name, {
  String? barcode,
  String? brand,
  String shape = 'jar',
}) => ProductRow(
  id: id(n),
  barcode: barcode,
  name: name,
  brand: brand,
  packageDescription: null,
  shape: null,
  resolvedShape: shape,
  typicalShelfLifeDays: null,
  openedShelfLifeDays: null,
);

ItemRow item(
  int n, {
  int productId = 10,
  int placeId = 1,
  int count = 1,
  String? expiryDate = '2026-12-10',
  bool monthOnly = false,
  String? openedOn,
  int? openedShelfLifeDays,
  bool closed = false,
  bool countsPieces = false,
}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: id(placeId),
  count: count,
  expiryDate: expiryDate,
  expiryMonthOnly: monthOnly,
  openedOn: openedOn,
  openedShelfLifeDays: openedShelfLifeDays,
  closed: closed,
  countsPieces: countsPieces,
  createdAt: '2026-12-01T08:00:${n.toString().padLeft(2, '0')}Z',
);

void main() {
  group('pantryView', () {
    test('places are the ones not deleted, by position', () {
      final view = pantryView(
        SyncState(
          places: [
            place(2, 'Pantry', 1, type: 'pantry'),
            place(1, 'Fridge', 0),
          ],
          deletedPlaces: [place(3, 'Cellar', 2, type: 'other')],
        ),
      );
      expect(view.places.map((p) => p.name), ['Fridge', 'Pantry']);
      expect(view.places.map((p) => p.type), [
        PlaceType.fridge,
        PlaceType.pantry,
      ]);
    });

    test('days out of range from another client do not throw', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [product(10, 'Yogurt')],
          items: [
            item(
              20,
              expiryDate: null,
              openedOn: '2026-12-05',
              openedShelfLifeDays: 999999999,
            ),
          ],
        ),
      );
      expect(view.items.single.expiry?.date, DateTime(2036, 12, 2));
    });

    test('identical items make one row; an opened one has its own', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [product(10, 'Yogurt')],
          items: [
            item(20, count: 2),
            item(21, count: 3),
            item(22, openedOn: '2026-12-05', openedShelfLifeDays: 2),
          ],
        ),
      );
      expect(view.items, hasLength(2));
      final row = view.items.firstWhere((i) => i.id == id(20));
      expect(row.count, 5);
      expect(row.name, 'Yogurt');
      expect(row.placeId, id(1));
      expect(row.expiry!.date, DateTime(2026, 12, 10));
      expect(row.expiry!.monthOnly, isFalse);

      final opened = view.items.firstWhere((i) => i.id == id(22));
      expect(opened.count, 1);
      // Opened on the 5th, good for 2 days: earlier than the printed date.
      expect(opened.expiry!.date, DateTime(2026, 12, 7));
    });

    test('items that differ only in countsPieces are two rows', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [product(10, 'Yogurt')],
          items: [
            item(20, count: 2),
            item(21, count: 3, countsPieces: true),
            item(22, count: 1, countsPieces: true),
          ],
        ),
      );
      expect(view.items, hasLength(2));
      expect(view.items.firstWhere((i) => i.id == id(20)).count, 2);
      expect(view.items.firstWhere((i) => i.id == id(21)).count, 4);
    });

    test('a date without the day is month only unless opened', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [product(10, 'Rice')],
          items: [
            item(20, expiryDate: '2027-03-01', monthOnly: true),
            item(
              21,
              expiryDate: '2027-03-01',
              monthOnly: true,
              openedOn: '2026-12-01',
              openedShelfLifeDays: 365,
            ),
            item(22, expiryDate: null),
          ],
        ),
      );
      final closedPack = view.items.firstWhere((i) => i.id == id(20));
      expect(closedPack.expiry!.monthOnly, isTrue);
      expect(closedPack.expiry!.effectiveDate, DateTime(2027, 3, 31));

      final opened = view.items.firstWhere((i) => i.id == id(21));
      expect(opened.expiry!.monthOnly, isFalse);
      expect(opened.expiry!.date, DateTime(2027, 3, 31));

      expect(view.items.firstWhere((i) => i.id == id(22)).expiry, isNull);
    });

    test('closed items and items in deleted places are left out', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          deletedPlaces: [place(2, 'Cellar', 1, type: 'other')],
          products: [product(10, 'Yogurt')],
          items: [
            item(20, count: 0, closed: true),
            item(21, placeId: 2),
            item(22, expiryDate: '2026-12-20'),
          ],
        ),
      );
      expect(view.items.map((i) => i.id), [id(22)]);
    });

    test('the shape comes from the resolved shape', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [
            product(10, 'Eggs', shape: 'egg-carton'),
            product(11, 'Soup', shape: 'pouch'),
            product(12, 'Milk', shape: 'carton'),
          ],
          items: [
            item(20, productId: 10),
            item(21, productId: 11),
            item(22, productId: 12),
          ],
        ),
      );
      expect(view.items.map((i) => i.shape), [
        PackageShape.eggCarton,
        PackageShape.generic,
        PackageShape.carton,
      ]);
    });

    test('a row carries the brand of the product, if any', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [
            product(10, 'Arrosto di suino', brand: ' Lidl '),
            product(11, 'Pane', brand: '  '),
          ],
          items: [item(20), item(21, productId: 11)],
        ),
      );
      final brands = {for (final i in view.items) i.name: i.brand};
      expect(brands, {'Arrosto di suino': 'Lidl', 'Pane': null});
    });

    test('a product without a name is shown by its barcode', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [product(10, null, barcode: '4006381333931')],
          items: [item(20)],
        ),
      );
      expect(view.items.single.name, '4006381333931');
    });

    test('an item of a merged product takes the name of the product', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [product(11, 'Yogurt')],
          productAliases: [
            ProductAliasRow(oldProductId: id(10), productId: id(11)),
          ],
          items: [item(20, productId: 10)],
        ),
      );
      expect(view.items.single.name, 'Yogurt');
      expect(view.items.single.productId, id(11));
    });

    test('a row lists its identical items, oldest first', () {
      final view = pantryView(
        SyncState(
          places: [place(1, 'Fridge', 0)],
          products: [product(10, 'Yogurt')],
          items: [
            item(21, count: 2),
            item(20, count: 1),
            item(22, openedOn: '2026-12-05'),
          ],
        ),
      );
      final row = view.items.firstWhere((i) => !i.opened);
      expect(row.id, id(20));
      expect(row.itemIds, [id(20), id(21)]);
      expect(row.productId, id(10));
      final opened = view.items.firstWhere((i) => i.opened);
      expect(opened.itemIds, [id(22)]);
    });
  });

  group('nowIn', () {
    setUpAll(tz.initializeTimeZones);

    test('is the time in the time zone of the account', () {
      final now = nowIn('Pacific/Auckland', DateTime.utc(2026, 12, 7, 12));
      expect(now.year, 2026);
      expect(now.month, 12);
      expect(now.day, 8);
      expect(now.hour, 1);
    });

    test('an unknown time zone gives the time of the phone', () {
      final utc = DateTime.utc(2026, 12, 7, 12);
      final now = nowIn('Mars/Base', utc);
      final local = utc.toLocal();
      expect(
        [now.year, now.month, now.day, now.hour],
        [local.year, local.month, local.day, local.hour],
      );
    });
  });
}
