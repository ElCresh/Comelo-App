import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/pantry/product_search.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:flutter_test/flutter_test.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

PlaceRow place(int n, String name, int position) =>
    PlaceRow(id: id(n), name: name, type: 'fridge', position: position);

ProductRow product(
  int n,
  String? name, {
  String? brand,
  String? barcode,
  String? package,
  String shape = 'jar',
}) => ProductRow(
  id: id(n),
  barcode: barcode,
  name: name,
  brand: brand,
  packageDescription: package,
  shape: null,
  resolvedShape: shape,
  typicalShelfLifeDays: null,
  openedShelfLifeDays: null,
);

ItemRow item(
  int n, {
  required int productId,
  int placeId = 1,
  bool closed = false,
  required String createdAt,
}) => ItemRow(
  id: id(n),
  productId: id(productId),
  placeId: id(placeId),
  count: 1,
  expiryDate: '2026-12-20',
  expiryMonthOnly: false,
  openedOn: null,
  openedShelfLifeDays: null,
  closed: closed,
  createdAt: createdAt,
);

/// Fridge (1), freezer (2) and pantry (3). Greek yogurt (10) was last put
/// away on 3 December, the coffee (11) on 5 December, the drinking yogurt
/// (12) never; the barcode-only product (13) has no name.
SyncState state() => SyncState(
  places: [
    place(2, 'Freezer', 1),
    place(1, 'Fridge', 0),
    place(3, 'Pantry', 2),
  ],
  products: [
    product(
      10,
      'Yogurt greco',
      brand: 'Fage',
      package: '170 g',
      barcode: '5201054017036',
    ),
    product(11, 'Caffè', brand: 'Lavazza', shape: 'bag'),
    product(12, 'Yogurt da bere', brand: 'Yomo', shape: 'carton'),
    product(13, null, barcode: '4006381333931'),
  ],
  items: [
    item(20, productId: 10, createdAt: '2026-12-01T08:00:00Z'),
    item(21, productId: 10, createdAt: '2026-12-03T08:00:00Z', closed: true),
    item(22, productId: 11, createdAt: '2026-12-05T08:00:00Z', placeId: 3),
  ],
);

void main() {
  group('searchCatalog', () {
    List<String> names(String text) => [
      for (final m in searchCatalog(state(), text)) m.name,
    ];

    test('finds a product by a part of its name, whatever the case', () {
      expect(names('yogurt'), ['Yogurt greco', 'Yogurt da bere']);
      expect(names('GRECO'), ['Yogurt greco']);
    });

    test('ignores accents on both sides', () {
      expect(names('caffe'), ['Caffè']);
      expect(names('Caffé'), ['Caffè']);
    });

    test('finds a product by its brand', () {
      expect(names('lavazza'), ['Caffè']);
    });

    test('the exact barcode finds the product', () {
      expect(names('5201054017036'), ['Yogurt greco']);
    });

    test('a UPC-A code finds the product by its EAN-13', () {
      // The UPC-A 006381333931 is the EAN-13 0006381333931.
      final shown = SyncState(
        places: state().places,
        products: [product(14, 'Tea', barcode: '0006381333931')],
      );
      expect(
        [for (final m in searchCatalog(shown, '006381333931')) m.name],
        ['Tea'],
      );
    });

    test('a product with no name is shown by its barcode', () {
      final match = searchCatalog(state(), '4006381333931').single;
      expect(match.name, '4006381333931');
      expect(match.barcode, '4006381333931');
    });

    test('the products used most recently come first, closed items too', () {
      // Coffee 5 Dec, Greek yogurt 3 Dec (closed item), then the products
      // never put away, by name.
      expect(names(''), [
        'Caffè',
        'Yogurt greco',
        '4006381333931',
        'Yogurt da bere',
      ]);
    });

    test('a match carries what the form shows', () {
      final match = searchCatalog(state(), 'greco').single;
      expect(match.productId, id(10));
      expect(match.brand, 'Fage');
      expect(match.packageDescription, '170 g');
      expect(match.shape, PackageShape.jar);
      expect(match.lastUsedAt, '2026-12-03T08:00:00Z');
    });

    test('no match gives an empty list', () {
      expect(searchCatalog(state(), 'pasta'), isEmpty);
    });
  });

  group('proposedPlace', () {
    test('is the place of the most recent item, even closed', () {
      final shown = SyncState(
        places: state().places,
        products: state().products,
        items: [
          item(20, productId: 10, createdAt: '2026-12-01T08:00:00Z'),
          item(
            21,
            productId: 10,
            placeId: 2,
            closed: true,
            createdAt: '2026-12-04T08:00:00Z',
          ),
          item(22, productId: 11, createdAt: '2026-12-06T08:00:00Z'),
        ],
      );
      expect(proposedPlace(shown, id(10)), id(2));
    });

    test('follows the items of a product merged into it', () {
      final shown = SyncState(
        places: state().places,
        products: state().products,
        items: [
          item(20, productId: 10, createdAt: '2026-12-01T08:00:00Z'),
          item(
            21,
            productId: 15,
            placeId: 3,
            createdAt: '2026-12-02T08:00:00Z',
          ),
        ],
        productAliases: [
          ProductAliasRow(oldProductId: id(15), productId: id(10)),
        ],
      );
      expect(proposedPlace(shown, id(10)), id(3));
    });

    test('skips an item in a place that is gone', () {
      final shown = SyncState(
        places: state().places,
        products: state().products,
        items: [
          item(20, productId: 10, createdAt: '2026-12-01T08:00:00Z'),
          item(
            21,
            productId: 10,
            placeId: 9,
            createdAt: '2026-12-02T08:00:00Z',
          ),
        ],
      );
      expect(proposedPlace(shown, id(10)), id(1));
    });

    test('is the first place for a product never put away', () {
      expect(proposedPlace(state(), id(12)), id(1));
    });
  });
}
