// The pantry of the active household as the screens show it: the shown
// state turned into places and rows, and the time in the zone of the
// account.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/account_models.dart';
import '../data/shown_state.dart';
import '../domain/pantry_item.dart';
import '../domain/place.dart';
import '../providers.dart';
import '../sync/rules/expiry.dart';
import '../sync/rules/state.dart';

/// The places not deleted, by position, and one [PantryItem] per row of
/// [shown]: identical items (same product, place and expiry, not opened)
/// are one row with their counts added up, as in the sync rules. The id of
/// a row is the id of its oldest item; the product of a merged product is
/// the one it was merged into. A product with neither name nor barcode is
/// called [unnamed].
({List<Place> places, List<PantryItem> items}) pantryView(
  SyncState shown, {
  String unnamed = '',
}) {
  final placeRows = [...shown.places]
    ..sort((a, b) {
      final byPosition = a.position.compareTo(b.position);
      return byPosition != 0 ? byPosition : a.id.compareTo(b.id);
    });
  final places = [
    for (final p in placeRows)
      Place(
        id: p.id,
        name: p.name,
        type: PlaceType.values.asNameMap()[p.type] ?? PlaceType.other,
        position: p.position,
      ),
  ];
  final placeIds = {for (final p in places) p.id};
  final products = {for (final p in shown.products) p.id: p};
  final aliases = {
    for (final a in shown.productAliases) a.oldProductId: a.productId,
  };

  // Oldest first, as the rules order the items of a row.
  final open = [
    for (final i in shown.items)
      if (!i.closed && i.count > 0 && placeIds.contains(i.placeId)) i,
  ]..sort(_byCreation);

  final rows = <Object, ({ItemRow first, int count, List<String> ids})>{};
  for (final i in open) {
    final Object key = i.openedOn != null
        ? i.id
        : (
            i.productId,
            i.placeId,
            i.expiryDate,
            i.expiryMonthOnly,
            i.countsPieces,
          );
    final row = rows[key];
    rows[key] = row == null
        ? (first: i, count: i.count, ids: [i.id])
        : (
            first: row.first,
            count: row.count + i.count,
            ids: row.ids..add(i.id),
          );
  }

  final items = [
    for (final (:first, :count, :ids) in rows.values)
      _pantryItem(
        first,
        count,
        ids,
        products[first.productId] ?? products[aliases[first.productId]],
        unnamed,
      ),
  ];
  return (places: places, items: items);
}

/// The row of [items] that [row] has become after a change of the shown
/// state: the one with the same oldest item, else one that still holds
/// one of its items (the oldest was used up elsewhere). Null when the row
/// is gone.
PantryItem? followRow(List<PantryItem> items, PantryItem row) {
  for (final i in items) {
    if (i.id == row.id) return i;
  }
  final ids = row.itemIds.toSet();
  for (final i in items) {
    if (i.itemIds.any(ids.contains)) return i;
  }
  return null;
}

int _byCreation(ItemRow a, ItemRow b) {
  final byTime = a.createdAt.compareTo(b.createdAt);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}

PantryItem _pantryItem(
  ItemRow item,
  int count,
  List<String> itemIds,
  ProductRow? product,
  String unnamed,
) => PantryItem(
  id: item.id,
  productId: product?.id ?? item.productId,
  itemIds: List.unmodifiable(itemIds),
  name: _name(product, unnamed),
  brand: _brand(product),
  placeId: item.placeId,
  shape: _shape(product?.resolvedShape),
  packageDescription: product?.packageDescription,
  expiry: _expiry(item),
  count: count,
  opened: item.openedOn != null,
  countsPieces: item.countsPieces,
);

String _name(ProductRow? product, String unnamed) {
  final name = product?.name?.trim();
  if (name != null && name.isNotEmpty) return name;
  return product?.barcode ?? unnamed;
}

String? _brand(ProductRow? product) {
  final brand = product?.brand?.trim();
  return brand == null || brand.isEmpty ? null : brand;
}

final Map<String, PackageShape> _shapes = {
  for (final shape in PackageShape.values) shape.assetName: shape,
};

PackageShape _shape(String? resolved) =>
    _shapes[resolved] ?? PackageShape.generic;

ExpiryDate? _expiry(ItemRow item) {
  final effective = effectiveExpiry(
    expiryDate: item.expiryDate,
    expiryMonthOnly: item.expiryMonthOnly,
    openedOn: item.openedOn,
    openedShelfLifeDays: item.openedShelfLifeDays,
  );
  if (effective == null) return null;
  final printed = item.expiryDate;
  if (item.expiryMonthOnly && item.openedOn == null && printed != null) {
    return ExpiryDate(_date(printed), monthOnly: true);
  }
  return ExpiryDate(_date(effective));
}

DateTime _date(String date) {
  final parts = date.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}

/// The wall-clock time at [utcNow] in [timezone], an IANA name; the time of
/// the phone when the name is unknown. The time zone database must be
/// loaded first (`initializeTimeZones`).
DateTime nowIn(String timezone, DateTime utcNow) {
  final tz.Location location;
  try {
    location = tz.getLocation(timezone);
  } on Exception {
    return utcNow.toLocal();
  }
  final t = tz.TZDateTime.from(utcNow, location);
  return DateTime(
    t.year,
    t.month,
    t.day,
    t.hour,
    t.minute,
    t.second,
    t.millisecond,
  );
}

/// How many days ahead the shelf looks until the settings are on the
/// device.
const defaultThresholdDays = 7;

/// The wall-clock time at [now] in the time zone of the account; the time
/// of the phone before the settings are stored.
DateTime accountNow(AppSettings? settings, DateTime now) =>
    settings == null ? now.toLocal() : nowIn(settings.timezone, now.toUtc());

/// The wall-clock time in the zone of the account, as [accountNow]. It is
/// read again at the next midnight of that zone, so the dates the screens
/// show move on with the day while the app stays open.
final accountNowProvider = Provider.autoDispose<DateTime>((ref) {
  final settings = ref.watch(settingsProvider).valueOrNull;
  final now = accountNow(settings, ref.watch(clockProvider)());
  // Wall-clock times, compared as UTC so no zone shifts them. A timer that
  // fires a little early finds the same day and waits again.
  final wall = DateTime.utc(
    now.year,
    now.month,
    now.day,
    now.hour,
    now.minute,
    now.second,
    now.millisecond,
  );
  final midnight = DateTime.utc(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(wall), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return now;
});

/// The preference that keeps the household chosen on the device.
const activeHouseholdKey = 'active_household';

/// The household whose pantry is shown: the one chosen, else the first by
/// name. When the chosen household goes away (left, deleted, or the person
/// removed from it) the choice is forgotten and the first one left by name
/// is shown. Null when the person has no household.
class ActiveHouseholdController extends StreamNotifier<HouseholdInfo?> {
  String? _chosen;
  List<HouseholdInfo> _households = const [];

  @override
  Stream<HouseholdInfo?> build() async* {
    final store = ref.watch(pantryStoreProvider);
    _chosen = await store.preference(activeHouseholdKey);
    await for (final households in store.watchHouseholds()) {
      _households = households;
      final chosen = _chosen;
      if (chosen != null && !households.any((h) => h.id == chosen)) {
        // Gone: a household that comes back later is not chosen again.
        _chosen = null;
        await store.setPreference(activeHouseholdKey, null);
      }
      yield _pick();
    }
  }

  HouseholdInfo? _pick() {
    for (final h in _households) {
      if (h.id == _chosen) return h;
    }
    return _households.isEmpty ? null : _households.first;
  }

  /// Shows the pantry of [householdId] and remembers the choice.
  Future<void> choose(String householdId) async {
    _chosen = householdId;
    state = AsyncData(_pick());
    await ref
        .read(pantryStoreProvider)
        .setPreference(activeHouseholdKey, householdId);
  }
}

final activeHouseholdProvider =
    StreamNotifierProvider<ActiveHouseholdController, HouseholdInfo?>(
      ActiveHouseholdController.new,
    );

/// The households of the person, by name.
final householdsProvider = StreamProvider<List<HouseholdInfo>>(
  (ref) => ref.watch(pantryStoreProvider).watchHouseholds(),
);

/// The settings of the account, or null before they are stored.
final settingsProvider = StreamProvider<AppSettings?>(
  (ref) => ref.watch(pantryStoreProvider).watchSettings(),
);

/// The shown state of a household: the server state with the queue
/// applied.
final shownStateProvider = StreamProvider.autoDispose.family<SyncState, String>(
  (ref, householdId) => watchShownState(
    ref.watch(pantryStoreProvider),
    householdId,
    clock: ref.watch(clockProvider),
  ),
);
