import 'package:comelo/sync/rules/operation_validators.dart';
import 'package:flutter_test/flutter_test.dart';

const itemId = 'b8d0f2a4-6c8e-4a1b-9d3f-5e7a9c1b3d5f';
const productId = '3f9d7b5a-1c3e-4a6f-8d2b-4e6a8c0e2f4a';
const placeId = '9b1f6c2e-4a7d-4e1b-8c3f-1d2e3f4a5b6c';

Map<String, Object?> operation(
  String type,
  Map<String, Object?> data, {
  String id = '41d2a6f0-1b3c-4e5d-8f7a-9b0c1d2e3f46',
  String occurredAt = '2026-12-06T08:42:00Z',
}) => {'id': id, 'type': type, 'occurred_at': occurredAt, 'data': data};

Map<String, Object?> consume({String? occurredAt, String? id}) => operation(
  'item.consume',
  {'item_id': itemId, 'count': 2},
  id: id ?? '41d2a6f0-1b3c-4e5d-8f7a-9b0c1d2e3f46',
  occurredAt: occurredAt ?? '2026-12-06T08:42:00Z',
);

Map<String, Object?> add(Map<String, Object?> extra) => operation('item.add', {
  'item_id': itemId,
  'product_id': productId,
  'place_id': placeId,
  'count': 1,
  ...extra,
});

void main() {
  test('the envelope formats follow ajv-formats', () {
    expect(isValidOperation(consume()), isTrue);
    expect(
      isValidOperation(consume(occurredAt: '2026-12-06t08:42:00+01:00')),
      isTrue,
    );
    expect(
      isValidOperation(consume(occurredAt: '2026-12-06 08:42:00.5z')),
      isTrue,
    );
    expect(
      isValidOperation(consume(occurredAt: '2026-12-06T08:42:00')),
      isFalse,
    );
    expect(
      isValidOperation(consume(occurredAt: '2026-02-30T08:42:00Z')),
      isFalse,
    );
    expect(
      isValidOperation(consume(id: '41D2A6F0-1B3C-4E5D-8F7A-9B0C1D2E3F46')),
      isTrue,
    );
    expect(
      isValidOperation(
        consume(id: 'urn:uuid:41d2a6f0-1b3c-4e5d-8f7a-9b0c1d2e3f46'),
      ),
      isTrue,
    );
    expect(isValidOperation(consume(id: 'not-a-uuid')), isFalse);
  });

  test('integers may be integral doubles, never fractions or strings', () {
    final data = {'item_id': itemId, 'count': 2.0};
    expect(isValidOperation(operation('item.consume', data)), isTrue);
    data['count'] = 2.5;
    expect(isValidOperation(operation('item.consume', data)), isFalse);
    expect(
      isValidOperation(
        operation('item.consume', {'item_id': itemId, 'count': '2'}),
      ),
      isFalse,
    );
    expect(
      isValidOperation(
        operation('item.consume', {'item_id': itemId, 'count': 0}),
      ),
      isFalse,
    );
  });

  test('dates are full dates', () {
    expect(isValidOperation(add({'expiry_date': '2028-02-29'})), isTrue);
    expect(isValidOperation(add({'expiry_date': '2027-02-29'})), isFalse);
    expect(isValidOperation(add({'expiry_date': '2027-2-01'})), isFalse);
  });

  test('a month-only expiry needs a date', () {
    expect(isValidOperation(add({'expiry_month_only': true})), isFalse);
    expect(
      isValidOperation(add({'expiry_month_only': true, 'expiry_date': null})),
      isFalse,
    );
    expect(isValidOperation(add({'expiry_month_only': false})), isTrue);
    expect(
      isValidOperation(
        add({'expiry_month_only': true, 'expiry_date': '2027-06-01'}),
      ),
      isTrue,
    );
  });

  test('item.update sends expiry_date and expiry_month_only together', () {
    Map<String, Object?> update(Map<String, Object?> extra) =>
        operation('item.update', {'item_id': itemId, ...extra});
    expect(isValidOperation(update({})), isTrue);
    expect(isValidOperation(update({'expiry_date': null})), isFalse);
    expect(isValidOperation(update({'expiry_month_only': false})), isFalse);
    expect(
      isValidOperation(
        update({'expiry_date': null, 'expiry_month_only': false}),
      ),
      isTrue,
    );
  });

  test('string lengths count code points', () {
    Map<String, Object?> create(String name) =>
        operation('product.create', {'product_id': productId, 'name': name});
    // 150 emoji are 300 UTF-16 code units but 150 code points.
    expect(isValidOperation(create('\u{1F34E}' * 150)), isTrue);
    expect(isValidOperation(create('\u{1F34E}' * 151)), isFalse);
    expect(isValidOperation(create('')), isFalse);
  });

  test('unknown types and extra fields are not valid', () {
    expect(
      isValidOperation(operation('item.freeze', {'item_id': itemId})),
      isFalse,
    );
    expect(isValidOperation({...consume(), 'extra': 1}), isFalse);
    expect(isValidOperation({...consume()}..remove('data')), isFalse);
  });

  test('a single field is checked as in the operation', () {
    expect(isValidProductField('name', 'b' * 150), isTrue);
    expect(isValidProductField('name', 'b' * 151), isFalse);
    expect(isValidProductField('brand', null), isTrue);
    expect(isValidProductField('opened_shelf_life_days', 0), isFalse);
    expect(isValidProductField('colour', 'red'), isFalse);
    expect(isValidItemUpdateField('opened_shelf_life_days', 1), isTrue);
    expect(isValidItemUpdateField('opened_shelf_life_days', 0), isFalse);
    expect(isValidItemUpdateField('opened_on', '2026-02-30'), isFalse);
    expect(isValidPlaceField('name', 'p' * 100), isTrue);
    expect(isValidPlaceField('name', 'p' * 101), isFalse);
    expect(isValidPlaceField('name', ''), isFalse);
    expect(isValidPlaceField('type', 'other'), isTrue);
    expect(isValidPlaceField('type', 'cellar'), isFalse);
  });
}
