// Rules that no fixture exercises, with the cases and values of
// tools/sync-fixtures.test.mjs in Comelo-Shared.

import 'package:comelo/sync/rules/apply_batch.dart';
import 'package:comelo/sync/rules/state.dart';
import 'package:flutter_test/flutter_test.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

const now = '2026-12-06T09:00:00Z';

Map<String, Object?> place(String id, String name, String type, int position) =>
    {'id': id, 'name': name, 'type': type, 'position': position};

Map<String, Object?> item(Map<String, Object?> fields) => {
  'expiry_date': null,
  'expiry_month_only': false,
  'opened_on': null,
  'opened_shelf_life_days': null,
  'closed': false,
  'created_at': '2026-12-01T10:00:00Z',
  ...fields,
};

Map<String, Object?> baseState() => {
  'places': [place(id(1), 'Fridge', 'fridge', 0)],
  'deleted_places': [place(id(2), 'Cellar', 'other', 3)],
  'products': [
    {
      'id': id(10),
      'barcode': null,
      'name': 'Leftovers',
      'brand': null,
      'package_description': null,
      'shape': null,
      'resolved_shape': 'generic',
      'typical_shelf_life_days': 3,
      'opened_shelf_life_days': null,
    },
  ],
  'items': [
    item({'id': id(20), 'product_id': id(10), 'place_id': id(1), 'count': 2}),
  ],
  'product_aliases': <Object?>[],
  'applied_operation_ids': <Object?>[],
  'other_household_ids': [id(90), id(91)],
};

Map<String, Object?> op(int n, String type, Map<String, Object?> data) => {
  'id': id(n),
  'type': type,
  'occurred_at': now,
  'data': data,
};

({SyncState state, List<Map<String, Object?>> results}) apply(
  Map<String, Object?> state,
  List<Map<String, Object?>> operations,
) {
  final out = applyBatch(SyncState.fromJson(state), operations, now: now);
  return (state: out.state, results: [for (final r in out.results) r.toJson()]);
}

ItemRow itemOf(SyncState state, int n) =>
    state.items.singleWhere((i) => i.id == id(n));

// Spill-over: identical items of a row shown as one.
Map<String, Object?> rowState() {
  final s = baseState();
  s['places'] = [
    ...s['places'] as List<Object?>,
    place(id(3), 'Pantry', 'pantry', 1),
  ];
  Map<String, Object?> at(int n, int place, int count, String expiry) => {
    'id': id(n),
    'product_id': id(10),
    'place_id': id(place),
    'count': count,
    'expiry_date': expiry,
  };
  s['items'] = [
    item(at(20, 1, 1, '2026-12-20')),
    // Identical, created later.
    item({...at(21, 1, 2, '2026-12-20'), 'created_at': '2026-12-03T10:00:00Z'}),
    // Identical, same created_at as 21: the lower id comes first.
    item({...at(22, 1, 1, '2026-12-20'), 'created_at': '2026-12-03T10:00:00Z'}),
    // Not identical: opened, other expiry, other place.
    item({...at(23, 1, 1, '2026-12-20'), 'opened_on': '2026-12-05'}),
    item(at(24, 1, 5, '2026-12-21')),
    item(at(25, 3, 5, '2026-12-20')),
  ];
  return s;
}

Map<String, List<Object>> counts(SyncState state) => {
  for (final i in state.items)
    i.id.substring(i.id.length - 2): [i.count, i.closed],
};

List<List<Object?>> statusAndReason(List<Map<String, Object?>> results) => [
  for (final r in results) [r['status'], r['reason']],
];

void main() {
  test('item.add into a deleted place restores it', () {
    final out = apply(baseState(), [
      op(100, 'item.add', {
        'item_id': id(21),
        'product_id': id(10),
        'place_id': id(2),
        'count': 1,
      }),
    ]);
    expect(out.results, [
      {
        'operation_id': id(100),
        'status': 'applied',
        'reason': 'place_restored',
      },
    ]);
    expect(out.state.deletedPlaces, isEmpty);
    expect(out.state.places.any((p) => p.id == id(2)), isTrue);
    expect(itemOf(out.state, 21).count, 1);
  });

  test('item.move into a deleted place is rejected', () {
    final out = apply(baseState(), [
      op(100, 'item.move', {
        'item_id': id(20),
        'count': 1,
        'place_id': id(2),
        'target_item_id': id(21),
      }),
    ]);
    expect(out.results, [
      {
        'operation_id': id(100),
        'status': 'rejected',
        'reason': 'place_deleted',
      },
    ]);
    expect(itemOf(out.state, 20).count, 2);
    expect(out.state.appliedOperationIds, [id(100)]);
  });

  test('ids used by another household', () {
    final out = apply(baseState(), [
      op(90, 'item.consume', {'item_id': id(20), 'count': 1}),
      op(101, 'place.create', {
        'place_id': id(91),
        'name': 'Shelf',
        'type': 'pantry',
        'position': 4,
      }),
      op(102, 'item.consume', {'item_id': id(99), 'count': 1}),
    ]);
    expect(out.results, [
      {'operation_id': id(90), 'status': 'rejected', 'reason': 'id_conflict'},
      {'operation_id': id(101), 'status': 'rejected', 'reason': 'id_conflict'},
      {'operation_id': id(102), 'status': 'rejected', 'reason': 'unknown_item'},
    ]);
    expect(itemOf(out.state, 20).count, 2);
    // The operation id owned by another household is not recorded.
    expect(out.state.appliedOperationIds, [id(101), id(102)]);
  });

  test('unknown operation types are rejected and recorded', () {
    final out = apply(baseState(), [
      {
        'id': id(100),
        'type': 'item.freeze',
        'occurred_at': now,
        'data': {'item_id': id(20)},
      },
      op(101, 'item.consume', {'item_id': id(20), 'count': 1}),
    ]);
    expect(out.results, [
      {
        'operation_id': id(100),
        'status': 'rejected',
        'reason': 'unsupported_operation',
      },
      {'operation_id': id(101), 'status': 'applied'},
    ]);
    expect(itemOf(out.state, 20).count, 1);
    expect(out.state.appliedOperationIds, [id(100), id(101)]);
  });

  test('data that does not match the type is invalid_data', () {
    final out = apply(baseState(), [
      op(100, 'item.consume', {'item_id': id(20)}),
      {'id': id(101), 'type': 'item.consume', 'occurred_at': now},
      op(102, 'place.create', {
        'place_id': id(3),
        'name': 'Shelf',
        'type': 'garage',
        'position': 1,
      }),
      op(103, 'item.consume', {'item_id': id(20), 'count': 1, 'extra': true}),
    ]);
    expect(
      [for (final r in out.results) r['reason']],
      ['invalid_data', 'invalid_data', 'invalid_data', 'invalid_data'],
    );
    expect(itemOf(out.state, 20).count, 2);
    expect(out.state.places, hasLength(1));
  });

  test('restricted barcodes are rejected, never cleared', () {
    final out = apply(baseState(), [
      op(100, 'product.create', {
        'product_id': id(11),
        'barcode': '2012345678906',
        'name': 'Ham',
      }),
      op(101, 'product.update', {
        'product_id': id(10),
        'barcode': '2912345678908',
      }),
    ]);
    expect(out.results, [
      {
        'operation_id': id(100),
        'status': 'rejected',
        'reason': 'invalid_barcode',
      },
      {
        'operation_id': id(101),
        'status': 'rejected',
        'reason': 'invalid_barcode',
      },
    ]);
    expect(out.state.products, hasLength(1));
    expect(out.state.products.single.barcode, isNull);
  });

  test('discard and remove spill over to identical items in order', () {
    final out = apply(rowState(), [
      op(100, 'item.discard', {'item_id': id(20), 'count': 2}),
      op(101, 'item.remove', {'item_id': id(20), 'count': 3}),
    ]);
    expect(out.results, [
      {'operation_id': id(100), 'status': 'applied'},
      {
        'operation_id': id(101),
        'status': 'reduced',
        'reason': 'insufficient_count',
      },
    ]);
    expect(counts(out.state), {
      '20': [0, true],
      '21': [0, true],
      '22': [0, true],
      '23': [1, false],
      '24': [5, false],
      '25': [5, false],
    });
  });

  test('a closed item with no identical items left is still item_closed', () {
    final s = rowState();
    s['items'] = [
      for (final i in s['items'] as List<Object?>)
        if ((i as Map)['id'] != id(21) && i['id'] != id(22)) i,
    ];
    final out = apply(s, [
      op(100, 'item.consume', {'item_id': id(20), 'count': 1}),
      op(101, 'item.consume', {'item_id': id(20), 'count': 1}),
      op(102, 'item.open', {
        'item_id': id(20),
        'new_item_id': id(30),
        'opened_on': '2026-12-06',
      }),
      op(103, 'item.move', {
        'item_id': id(20),
        'count': 1,
        'place_id': id(3),
        'target_item_id': id(25),
      }),
    ]);
    expect(statusAndReason(out.results), [
      ['applied', null],
      ['rejected', 'item_closed'],
      ['rejected', 'item_closed'],
      ['rejected', 'item_closed'],
    ]);
  });

  test('an opened item never spills over', () {
    final out = apply(rowState(), [
      op(100, 'item.consume', {'item_id': id(23), 'count': 2}),
    ]);
    expect(out.results, [
      {
        'operation_id': id(100),
        'status': 'reduced',
        'reason': 'insufficient_count',
      },
    ]);
    expect(counts(out.state)['21'], [2, false]);
  });

  test('item.move spills over to identical items', () {
    final out = apply(rowState(), [
      op(100, 'item.move', {
        'item_id': id(20),
        'count': 3,
        'place_id': id(3),
        'target_item_id': id(25),
      }),
      op(101, 'item.consume', {'item_id': id(20), 'count': 1}),
      op(102, 'item.move', {
        'item_id': id(20),
        'count': 1,
        'place_id': id(3),
        'target_item_id': id(26),
      }),
    ]);
    expect(statusAndReason(out.results), [
      ['applied', null],
      ['applied', null],
      ['rejected', 'item_closed'],
    ]);
    expect(counts(out.state), {
      '20': [0, true],
      '21': [0, true],
      '22': [0, true],
      '23': [1, false],
      '24': [5, false],
      '25': [8, false],
    });
  });

  test('applyBatch requires now', () {
    expect(
      () => applyBatch(SyncState.fromJson(baseState()), [], now: ''),
      throwsArgumentError,
    );
  });

  test('off_shape in the state decides the resolved shape and is kept', () {
    final state = baseState();
    final product = (state['products'] as List<Object?>).first as Map;
    product['off_shape'] = 'jar';
    product['resolved_shape'] = 'jar';
    final out = apply(state, [
      op(100, 'product.update', {'product_id': id(10), 'shape': 'bag'}),
      op(101, 'product.update', {'product_id': id(10), 'shape': null}),
    ]);
    expect(out.state.products.single.resolvedShape, 'jar');
    expect(out.state.products.single.offShape, 'jar');
    expect(out.state.products.single.toJson()['off_shape'], 'jar');
  });

  test('a product without off_shape does not gain one', () {
    final out = apply(baseState(), [
      op(100, 'product.update', {'product_id': id(10), 'shape': 'bag'}),
    ]);
    expect(out.state.products.single.resolvedShape, 'bag');
    expect(
      out.state.products.single.toJson().containsKey('off_shape'),
      isFalse,
    );
  });

  test('resolvedShape prefers the user shape, then the off shape', () {
    expect(resolvedShape('bag', 'jar'), 'bag');
    expect(resolvedShape(null, 'jar'), 'jar');
    expect(resolvedShape(null, null), 'generic');
  });
}
