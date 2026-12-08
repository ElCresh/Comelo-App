// How the server applies sync operations: a port of applyBatch in
// tools/sync-reference.mjs of Comelo-Shared, checked against the fixtures in
// api/fixtures/sync/. Each rule keeps the name and the order of checks of the
// reference. The rules work on a JSON copy of the state, as the reference
// does, so that each step reads like the rule it ports.

import 'barcode.dart';
import 'operation_validators.dart';
import 'state.dart';

typedef _Json = Map<String, Object?>;
typedef _Result = ({OperationStatus status, String? reason});

/// The shape a product is drawn with: the user's shape, then the shape
/// derived from Open Food Facts, then `generic`.
String resolvedShape(String? shape, String? offShape) =>
    shape ?? offShape ?? 'generic';

const _productFields = [
  'barcode',
  'name',
  'brand',
  'package_description',
  'shape',
  'typical_shelf_life_days',
  'opened_shelf_life_days',
  'units_per_package',
];

// Mirrors byOrder: created_at, then id.
int _byOrder(_Json a, _Json b) {
  final byCreatedAt = (a['created_at'] as String).compareTo(
    b['created_at'] as String,
  );
  return byCreatedAt != 0
      ? byCreatedAt
      : (a['id'] as String).compareTo(b['id'] as String);
}

String _firstOfMonth(String date) => '${date.substring(0, 8)}01';

// Mirrors normalizeExpiry.
_Json _normalizeExpiry(Object? expiryDate, Object? expiryMonthOnly) {
  if (expiryDate == null) {
    return {'expiry_date': null, 'expiry_month_only': false};
  }
  if (expiryMonthOnly == true) {
    return {
      'expiry_date': _firstOfMonth(expiryDate as String),
      'expiry_month_only': true,
    };
  }
  return {'expiry_date': expiryDate, 'expiry_month_only': false};
}

_Result _ok([String? reason]) =>
    (status: OperationStatus.applied, reason: reason);
_Result _reduced(String reason) =>
    (status: OperationStatus.reduced, reason: reason);
_Result _rejected(String reason) =>
    (status: OperationStatus.rejected, reason: reason);

// Integers of the contract may arrive as integral doubles; the state keeps
// them as int.
Object? _intIfIntegral(Object? value) =>
    value is double ? value.toInt() : value;

/// Applies [operations] in order, as one sync request does, and returns the
/// new state with one result per operation. [state] is not modified.
///
/// [operations] are JSON maps as sent by the device; each must match
/// `OperationEnvelope` (a string `id` at least). [now] is the server time of
/// the request, which becomes `created_at` of the items it creates.
({SyncState state, List<OperationOutcome> results}) applyBatch(
  SyncState state,
  List<Map<String, Object?>> operations, {
  required String now,
}) {
  if (now.isEmpty) throw ArgumentError.value(now, 'now', 'is required');

  final json = state.toJson();
  List<_Json> rows(String key) => [
    for (final row in json[key] as List<Object?>) row as _Json,
  ];
  final places = rows('places');
  final deletedPlaces = rows('deleted_places');
  final products = rows('products');
  final items = rows('items');
  final productAliases = rows('product_aliases');
  final appliedOperationIds = [...state.appliedOperationIds];

  // The off shape is not part of Product. A fixture product can state it
  // with the fixture-only field off_shape (kept in the state); without it, a
  // product without a user shape whose resolved shape is not generic is read
  // as having that off shape.
  final offShapes = <String, String?>{
    for (final p in products)
      p['id'] as String: p.containsKey('off_shape')
          ? p['off_shape'] as String?
          : p['shape'] == null && p['resolved_shape'] != 'generic'
          ? p['resolved_shape'] as String?
          : null,
  };
  final other = state.otherHouseholdIds.toSet();
  final recorded = state.appliedOperationIds.toSet();

  _Json? findIn(List<_Json> list, String key, Object? id) {
    for (final row in list) {
      if (row[key] == id) return row;
    }
    return null;
  }

  _Json? findPlace(Object? id) => findIn(places, 'id', id);
  _Json? findDeletedPlace(Object? id) => findIn(deletedPlaces, 'id', id);
  _Json? findProduct(Object? id) => findIn(products, 'id', id);
  _Json? findItem(Object? id) => findIn(items, 'id', id);
  _Json? findAlias(Object? id) => findIn(productAliases, 'old_product_id', id);

  // Mirrors refreshShape.
  void refreshShape(_Json p) {
    final off = offShapes[p['id']];
    p['resolved_shape'] = resolvedShape(p['shape'] as String?, off);
    if (p.containsKey('off_shape')) p['off_shape'] = off;
  }

  // Mirrors restorePlace.
  void restorePlace(Object? id) {
    final place = findDeletedPlace(id)!;
    deletedPlaces.removeWhere((p) => p['id'] == id);
    places.add(place);
  }

  // Mirrors close.
  void close(_Json item) {
    if (item['count'] == 0) item['closed'] = true;
  }

  // Mirrors identicalTo: items identical to `item` (same product, place and
  // expiry and counts_pieces, not opened, not closed), oldest first: created_at, then id. An
  // opened item has no identical items.
  List<_Json> identicalTo(_Json item) => item['opened_on'] != null
      ? []
      : (items
            .where(
              (i) =>
                  i['id'] != item['id'] &&
                  i['product_id'] == item['product_id'] &&
                  i['place_id'] == item['place_id'] &&
                  i['expiry_date'] == item['expiry_date'] &&
                  i['expiry_month_only'] == item['expiry_month_only'] &&
                  i['counts_pieces'] == item['counts_pieces'] &&
                  i['opened_on'] == null &&
                  i['closed'] != true,
            )
            .toList()
          ..sort(_byOrder));

  // Mirrors group: the item itself, then its identical items, a row shown
  // as one on the devices.
  List<_Json> group(_Json item) => [item, ...identicalTo(item)];

  // Mirrors available.
  int available(_Json item) => group(
    item,
  ).fold(0, (n, i) => n + (i['closed'] == true ? 0 : i['count'] as int));

  // Mirrors takeFromGroup: takes up to `count` packages from the group of
  // `item`; returns the number taken.
  int takeFromGroup(_Json item, int count) {
    var taken = 0;
    for (final i in group(item)) {
      if (taken == count) break;
      if (i['closed'] == true) continue;
      final current = i['count'] as int;
      final k = count - taken < current ? count - taken : current;
      i['count'] = current - k;
      close(i);
      taken += k;
    }
    return taken;
  }

  // Mirrors take: item.consume, item.discard and item.remove.
  _Result take(_Json d) {
    final item = findItem(d['item_id']);
    if (item == null) return _rejected('unknown_item');
    if (available(item) == 0) return _rejected('item_closed');
    final count = d['count'] as int;
    final k = takeFromGroup(item, count);
    return k < count ? _reduced('insufficient_count') : _ok();
  }

  final rules = <String, _Result Function(_Json d)>{
    'place.create': (d) {
      if (findPlace(d['place_id']) != null ||
          findDeletedPlace(d['place_id']) != null ||
          other.contains(d['place_id'])) {
        return _rejected('id_conflict');
      }
      places.add({
        'id': d['place_id'],
        'name': d['name'],
        'type': d['type'],
        'position': d['position'],
      });
      return _ok();
    },
    'place.update': (d) {
      if (findDeletedPlace(d['place_id']) != null) {
        return _rejected('place_deleted');
      }
      final place = findPlace(d['place_id']);
      if (place == null) return _rejected('unknown_place');
      for (final f in const ['name', 'type', 'position']) {
        if (d.containsKey(f)) place[f] = d[f];
      }
      return _ok();
    },
    'place.delete': (d) {
      if (findDeletedPlace(d['place_id']) != null) return _ok();
      final place = findPlace(d['place_id']);
      if (place == null) return _rejected('unknown_place');
      if (items.any(
        (i) => i['place_id'] == d['place_id'] && i['closed'] != true,
      )) {
        return _rejected('place_not_empty');
      }
      places.removeWhere((p) => p['id'] == d['place_id']);
      deletedPlaces.add(place);
      return _ok();
    },
    'product.create': (d) {
      if (findProduct(d['product_id']) != null ||
          findAlias(d['product_id']) != null ||
          other.contains(d['product_id'])) {
        return _rejected('id_conflict');
      }
      final fields = <String, Object?>{for (final f in _productFields) f: d[f]};
      final code = fields['barcode'] as String?;
      if (code != null) {
        final barcode = normalizeBarcode(code);
        if (barcode == null || isRestrictedBarcode(code)) {
          return _rejected('invalid_barcode');
        }
        fields['barcode'] = barcode;
      }
      if (fields['barcode'] == null && fields['name'] == null) {
        return _rejected('invalid_data');
      }
      final existing = fields['barcode'] == null
          ? null
          : findIn(products, 'barcode', fields['barcode']);
      if (existing != null) {
        productAliases.add({
          'old_product_id': d['product_id'],
          'product_id': existing['id'],
        });
        for (final f in _productFields) {
          if (existing[f] == null) existing[f] = fields[f];
        }
        refreshShape(existing);
        return _ok('merged');
      }
      final product = <String, Object?>{
        'id': d['product_id'],
        ...fields,
        'resolved_shape': 'generic',
      };
      offShapes[product['id'] as String] = null;
      refreshShape(product);
      products.add(product);
      return _ok();
    },
    'product.update': (d) {
      final product = findProduct(d['product_id']);
      if (product == null) return _rejected('unknown_product');
      final changes = <String, Object?>{
        for (final f in _productFields)
          if (d.containsKey(f)) f: d[f],
      };
      final code = changes['barcode'] as String?;
      if (code != null) {
        final barcode = normalizeBarcode(code);
        if (barcode == null || isRestrictedBarcode(code)) {
          return _rejected('invalid_barcode');
        }
        changes['barcode'] = barcode;
        if (products.any(
          (p) => p['id'] != product['id'] && p['barcode'] == barcode,
        )) {
          return _rejected('barcode_in_use');
        }
      }
      final after = {...product, ...changes};
      if (after['barcode'] == null && after['name'] == null) {
        return _rejected('invalid_data');
      }
      product.addAll(changes);
      refreshShape(product);
      return _ok();
    },
    'item.add': (d) {
      final existing = findItem(d['item_id']);
      if (existing != null) {
        if (existing['opened_on'] != null) return _rejected('item_opened');
        existing['count'] = (existing['count'] as int) + (d['count'] as int);
        existing['closed'] = false;
        if (findDeletedPlace(existing['place_id']) != null) {
          restorePlace(existing['place_id']);
          return _ok('place_restored');
        }
        return _ok();
      }
      if (other.contains(d['item_id'])) return _rejected('id_conflict');
      if (findProduct(d['product_id']) == null) {
        return _rejected('unknown_product');
      }
      final deleted = findDeletedPlace(d['place_id']);
      if (deleted == null && findPlace(d['place_id']) == null) {
        return _rejected('unknown_place');
      }
      if (deleted != null) restorePlace(d['place_id']);
      items.add({
        'id': d['item_id'],
        'product_id': d['product_id'],
        'place_id': d['place_id'],
        'count': d['count'],
        ..._normalizeExpiry(d['expiry_date'], d['expiry_month_only'] ?? false),
        'opened_on': null,
        'opened_shelf_life_days': null,
        'closed': false,
        'counts_pieces': d['counts_pieces'] ?? false,
        'created_at': now,
      });
      return deleted != null ? _ok('place_restored') : _ok();
    },
    'item.consume': take,
    'item.discard': take,
    'item.remove': take,
    'item.open': (d) {
      final target = findItem(d['item_id']);
      if (target == null) return _rejected('unknown_item');
      // A closed item opens a package of its oldest identical item instead.
      final source = target['closed'] == true
          ? identicalTo(target).firstOrNull
          : target;
      if (source == null) return _rejected('item_closed');
      if (source['opened_on'] != null) return _rejected('already_opened');
      if (findItem(d['new_item_id']) != null ||
          other.contains(d['new_item_id'])) {
        return _rejected('id_conflict');
      }
      final product = findProduct(source['product_id']);
      source['count'] = (source['count'] as int) - 1;
      close(source);
      items.add({
        'id': d['new_item_id'],
        'product_id': source['product_id'],
        'place_id': source['place_id'],
        'count': 1,
        'expiry_date': source['expiry_date'],
        'expiry_month_only': source['expiry_month_only'],
        'opened_on': d['opened_on'],
        'opened_shelf_life_days':
            d['opened_shelf_life_days'] ?? product?['opened_shelf_life_days'],
        'closed': false,
        'counts_pieces': source['counts_pieces'],
        'created_at': now,
      });
      if (d['opened_shelf_life_days'] != null && product != null) {
        product['opened_shelf_life_days'] = d['opened_shelf_life_days'];
        refreshShape(product);
      }
      return _ok();
    },
    'item.move': (d) {
      final source = findItem(d['item_id']);
      if (source == null) return _rejected('unknown_item');
      if (available(source) == 0) return _rejected('item_closed');
      if (findDeletedPlace(d['place_id']) != null) {
        return _rejected('place_deleted');
      }
      if (findPlace(d['place_id']) == null) return _rejected('unknown_place');
      if (d['place_id'] == source['place_id']) return _rejected('same_place');
      final target = findItem(d['target_item_id']);
      if (target != null) {
        final identical =
            target['product_id'] == source['product_id'] &&
            target['expiry_date'] == source['expiry_date'] &&
            target['expiry_month_only'] == source['expiry_month_only'] &&
            target['counts_pieces'] == source['counts_pieces'] &&
            target['place_id'] == d['place_id'] &&
            target['opened_on'] == null &&
            source['opened_on'] == null;
        if (!identical) return _rejected('target_mismatch');
      } else if (other.contains(d['target_item_id'])) {
        return _rejected('id_conflict');
      }
      final count = d['count'] as int;
      final k = takeFromGroup(source, count);
      if (target != null) {
        target['count'] = (target['count'] as int) + k;
        target['closed'] = false;
      } else {
        items.add({
          ...source,
          'id': d['target_item_id'],
          'place_id': d['place_id'],
          'count': k,
          'closed': false,
          'created_at': now,
        });
      }
      return k < count ? _reduced('insufficient_count') : _ok();
    },
    'item.split': (d) {
      final item = findItem(d['item_id']);
      if (item == null) return _rejected('unknown_item');
      if (item['closed'] == true) return _rejected('item_closed');
      if (item['counts_pieces'] == true) return _rejected('already_split');
      final units = d['units_per_package'] as int;
      if (item['opened_on'] != null) {
        if (findItem(d['new_item_id']) != null ||
            other.contains(d['new_item_id'])) {
          return _rejected('id_conflict');
        }
        // The opened package stays one opened piece; the others are new
        // unopened pieces.
        items.add({
          ...item,
          'id': d['new_item_id'],
          'count': units - 1,
          'opened_on': null,
          'opened_shelf_life_days': null,
          'counts_pieces': true,
          'created_at': now,
        });
      } else {
        item['count'] = (item['count'] as int) * units;
      }
      item['counts_pieces'] = true;
      return _ok();
    },
    'item.update': (d) {
      final item = findItem(d['item_id']);
      if (item == null) return _rejected('unknown_item');
      if (item['closed'] == true) return _rejected('item_closed');
      if ((d.containsKey('opened_on') ||
              d.containsKey('opened_shelf_life_days')) &&
          item['opened_on'] == null) {
        return _rejected('not_opened');
      }
      if (d.containsKey('opened_on') && d['opened_on'] == null) {
        return _rejected('opened_on_required');
      }
      if (d.containsKey('expiry_date')) {
        item.addAll(_normalizeExpiry(d['expiry_date'], d['expiry_month_only']));
      }
      if (d.containsKey('opened_on')) item['opened_on'] = d['opened_on'];
      if (d.containsKey('opened_shelf_life_days')) {
        item['opened_shelf_life_days'] = d['opened_shelf_life_days'];
      }
      return _ok();
    },
  };

  final results = <OperationOutcome>[];
  for (final op in operations) {
    final id = op['id'];
    if (id is! String) {
      throw ArgumentError.value(op, 'operations', 'operation without an id');
    }
    if (recorded.contains(id)) {
      results.add(
        OperationOutcome(operationId: id, status: OperationStatus.duplicate),
      );
      continue;
    }
    if (other.contains(id)) {
      results.add(
        OperationOutcome(
          operationId: id,
          status: OperationStatus.rejected,
          reason: 'id_conflict',
        ),
      );
      continue;
    }
    final type = op['type'];
    final validate = operationValidators[type];
    final invalid = validate == null
        ? 'unsupported_operation'
        : !validate(op)
        ? 'invalid_data'
        : null;
    if (invalid != null) {
      recorded.add(id);
      appliedOperationIds.add(id);
      results.add(
        OperationOutcome(
          operationId: id,
          status: OperationStatus.rejected,
          reason: invalid,
        ),
      );
      continue;
    }
    final data = <String, Object?>{
      for (final MapEntry(:key, :value) in (op['data'] as Map).entries)
        key as String: _intIfIntegral(value),
    };
    final productId = data['product_id'];
    if (productId is String) {
      final alias = findAlias(productId);
      // product.create keeps its own id: an alias id there is an id_conflict.
      if (alias != null && type != 'product.create') {
        data['product_id'] = alias['product_id'];
      }
    }
    final (:status, :reason) = rules[type]!(data);
    recorded.add(id);
    appliedOperationIds.add(id);
    results.add(
      OperationOutcome(operationId: id, status: status, reason: reason),
    );
  }

  return (
    state: SyncState.fromJson({
      ...json,
      'places': places,
      'deleted_places': deletedPlaces,
      'products': products,
      'items': items,
      'product_aliases': productAliases,
      'applied_operation_ids': appliedOperationIds,
    }),
    results: results,
  );
}
