import 'package:comelo/domain/pantry_item.dart';
import 'package:comelo/domain/urgency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 5, 10);
  const threshold = 7;

  Urgency urgency(DateTime date, {DateTime? at, int days = threshold}) =>
      urgencyOf(ExpiryDate(date), now: at ?? now, thresholdDays: days);

  PantryItem item(String name, DateTime? date) => PantryItem(
    id: name,
    productId: 'product-$name',
    itemIds: [name],
    name: name,
    placeId: 'fridge',
    shape: PackageShape.jar,
    expiry: date == null ? null : ExpiryDate(date),
  );

  test('expired when date is before today', () {
    expect(urgency(DateTime(2026, 12, 4)), Urgency.expired);
  });

  test('today, tomorrow, soon and later', () {
    expect(urgency(DateTime(2026, 12, 5)), Urgency.today);
    expect(urgency(DateTime(2026, 12, 6)), Urgency.tomorrow);
    expect(urgency(DateTime(2026, 12, 7)), Urgency.soon);
    expect(urgency(DateTime(2026, 12, 12)), Urgency.soon);
    expect(urgency(DateTime(2026, 12, 13)), Urgency.later);
  });

  test('none when expiry is null', () {
    expect(urgencyOf(null, now: now, thresholdDays: threshold), Urgency.none);
  });

  test('urgency uses calendar days', () {
    expect(
      urgency(DateTime(2026, 12, 6), at: DateTime(2026, 12, 5, 23, 59)),
      Urgency.tomorrow,
    );
  });

  test('daysUntil counts calendar days across DST changes', () {
    // Spans both the March and October/November DST changes of common zones;
    // the count must be exact whatever the machine time zone is.
    expect(
      daysUntil(ExpiryDate(DateTime(2026, 4, 5)), DateTime(2026, 3, 20, 23)),
      16,
    );
    expect(
      daysUntil(
        ExpiryDate(DateTime(2026, 11, 2)),
        DateTime(2026, 10, 24, 0, 30),
      ),
      9,
    );
    expect(
      daysUntil(
        ExpiryDate(DateTime(2026, 3, 29)),
        DateTime(2026, 3, 28, 23, 59),
      ),
      1,
    );
    expect(daysUntil(ExpiryDate(DateTime(2026, 12, 4)), now), -1);
  });

  test('month-only dates count as the last day of the month', () {
    final expiry = ExpiryDate(DateTime(2026, 12, 1), monthOnly: true);
    expect(expiry.effectiveDate, DateTime(2026, 12, 31));
    expect(
      urgencyOf(expiry, now: now, thresholdDays: threshold),
      Urgency.later,
    );
    expect(
      urgencyOf(expiry, now: DateTime(2026, 12, 28), thresholdDays: threshold),
      Urgency.soon,
    );
  });

  test('effectiveDate drops the time of day', () {
    expect(
      ExpiryDate(DateTime(2026, 12, 6, 18, 30)).effectiveDate,
      DateTime(2026, 12, 6),
    );
  });

  test('egg carton asset name is hyphenated', () {
    expect(PackageShape.eggCarton.assetName, 'egg-carton');
    expect(PackageShape.jar.assetName, 'jar');
  });

  test('showcase holds expired, today, tomorrow and soon, ordered by date', () {
    final items = [
      item('none', null),
      item('later', DateTime(2026, 12, 20)),
      item('soon', DateTime(2026, 12, 9)),
      item('tomorrow', DateTime(2026, 12, 6)),
      item('today', DateTime(2026, 12, 5)),
      item('expired', DateTime(2026, 12, 1)),
    ];
    final result = showcaseItems(items, now: now, thresholdDays: threshold);
    expect(result.map((i) => i.name), ['expired', 'today', 'tomorrow', 'soon']);
  });

  test('showcase breaks date ties by name', () {
    final items = [
      item('zucchini', DateTime(2026, 12, 6)),
      item('apple', DateTime(2026, 12, 6)),
    ];
    final result = showcaseItems(items, now: now, thresholdDays: threshold);
    expect(result.map((i) => i.name), ['apple', 'zucchini']);
  });

  test('showcase breaks date ties by name ignoring case', () {
    final items = [
      item('Zucchine', DateTime(2026, 12, 6)),
      item('burro', DateTime(2026, 12, 6)),
      item('Acciughe', DateTime(2026, 12, 6)),
    ];
    final result = showcaseItems(items, now: now, thresholdDays: threshold);
    expect(result.map((i) => i.name), ['Acciughe', 'burro', 'Zucchine']);
  });

  test('items compare by date, undated last, then by name ignoring case', () {
    final items = [
      item('sale', null),
      item('Burro', DateTime(2026, 12, 20)),
      item('acciughe', DateTime(2026, 12, 20)),
      item('Aceto', null),
      item('latte', DateTime(2026, 12, 6)),
    ]..sort(compareByExpiryThenName);
    expect(items.map((i) => i.name), [
      'latte',
      'acciughe',
      'Burro',
      'Aceto',
      'sale',
    ]);
  });

  test('threshold is configurable', () {
    final items = [item('milk', DateTime(2026, 12, 10))];
    expect(showcaseItems(items, now: now, thresholdDays: 3), isEmpty);
    expect(showcaseItems(items, now: now, thresholdDays: 7), hasLength(1));
  });
}
