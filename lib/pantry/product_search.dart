// The catalogue of the household as the add screen searches it: the
// products already had, found on the phone while typing, with no request.

import '../domain/pantry_item.dart';
import '../sync/rules/state.dart';

/// A product of the household found by [searchCatalog].
class CatalogMatch {
  const CatalogMatch({
    required this.productId,
    required this.name,
    this.brand,
    this.packageDescription,
    this.barcode,
    required this.shape,
    this.unitsPerPackage,
    this.lastUsedAt,
  });

  final String productId;

  /// The name of the product, or its barcode when it has none.
  final String name;
  final String? brand;
  final String? packageDescription;
  final String? barcode;
  final PackageShape shape;

  /// Pieces per package; null when not decided, which behaves as 1.
  final int? unitsPerPackage;

  /// `created_at` of its most recent package, opened or closed; null when
  /// it never had one.
  final String? lastUsedAt;
}

/// The products of [shown] whose name, brand or barcode holds [text],
/// whatever the case and the accents (an EAN-8 or UPC-A code is found in
/// the EAN-13 it pads to). The products used most recently come first,
/// then those never put away, by name. An empty text finds them all.
List<CatalogMatch> searchCatalog(SyncState shown, String text) {
  final query = foldForSearch(text.trim());
  final lastUsed = <String, String>{};
  final target = _aliasTargets(shown);
  for (final item in shown.items) {
    final productId = target[item.productId] ?? item.productId;
    final last = lastUsed[productId];
    if (last == null || item.createdAt.compareTo(last) > 0) {
      lastUsed[productId] = item.createdAt;
    }
  }

  bool matches(ProductRow p) =>
      foldForSearch(p.name ?? '').contains(query) ||
      foldForSearch(p.brand ?? '').contains(query) ||
      (p.barcode?.contains(query) ?? false);

  final found = [
    for (final p in shown.products)
      if (matches(p))
        CatalogMatch(
          productId: p.id,
          name: _nameOf(p),
          brand: p.brand,
          packageDescription: p.packageDescription,
          barcode: p.barcode,
          shape: _shapeOf(p.resolvedShape),
          unitsPerPackage: p.unitsPerPackage,
          lastUsedAt: lastUsed[p.id],
        ),
  ];
  return found..sort((a, b) {
    final aUsed = a.lastUsedAt;
    final bUsed = b.lastUsedAt;
    if (aUsed != bUsed) {
      if (aUsed == null) return 1;
      if (bUsed == null) return -1;
      return bUsed.compareTo(aUsed);
    }
    final byName = foldForSearch(a.name).compareTo(foldForSearch(b.name));
    return byName != 0 ? byName : a.productId.compareTo(b.productId);
  });
}

/// The place proposed for a new package of [productId]: the place of its
/// most recent package, opened or closed, if that place is still there;
/// otherwise the first place. Throws a [StateError] when the household has
/// no place.
String proposedPlace(SyncState shown, String productId) {
  final places = {for (final p in shown.places) p.id};
  final target = _aliasTargets(shown);
  ItemRow? latest;
  for (final item in shown.items) {
    if ((target[item.productId] ?? item.productId) != productId) continue;
    if (!places.contains(item.placeId)) continue;
    if (latest == null || _newer(item, latest)) latest = item;
  }
  if (latest != null) return latest.placeId;
  final first = [...shown.places]
    ..sort((a, b) {
      final byPosition = a.position.compareTo(b.position);
      return byPosition != 0 ? byPosition : a.id.compareTo(b.id);
    });
  if (first.isEmpty) throw StateError('The household has no place');
  return first.first.id;
}

bool _newer(ItemRow a, ItemRow b) {
  final byTime = a.createdAt.compareTo(b.createdAt);
  return byTime != 0 ? byTime > 0 : a.id.compareTo(b.id) > 0;
}

Map<String, String> _aliasTargets(SyncState shown) => {
  for (final a in shown.productAliases) a.oldProductId: a.productId,
};

String _nameOf(ProductRow product) {
  final name = product.name?.trim();
  if (name != null && name.isNotEmpty) return name;
  return product.barcode ?? '';
}

PackageShape _shapeOf(String resolved) => PackageShape.values.firstWhere(
  (s) => s.assetName == resolved,
  orElse: () => PackageShape.generic,
);

/// Accented Latin letters and the plain letter they are searched as.
const _accented = {
  'a': 'àáâãäåāăą',
  'c': 'çćč',
  'd': 'ď',
  'e': 'èéêëēėęě',
  'i': 'ìíîïīįı',
  'n': 'ñńň',
  'o': 'òóôõöøōő',
  'r': 'ŕř',
  's': 'śšş',
  't': 'ť',
  'u': 'ùúûüūůűų',
  'y': 'ýÿ',
  'z': 'žźż',
};

final Map<int, int> _plain = {
  for (final MapEntry(key: plain, value: letters) in _accented.entries)
    for (final letter in letters.runes) letter: plain.codeUnitAt(0),
};

/// [text] in lower case and without accents, as searches compare it.
String foldForSearch(String text) => String.fromCharCodes([
  for (final rune in text.toLowerCase().runes) _plain[rune] ?? rune,
]);
