// What the person does to the pantry, turned into operations of the API
// contract and appended to the queue of the household. The shown state
// changes at once; the scheduler sends the queue shortly after.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/pantry_store.dart';
import '../data/shown_state.dart';
import '../domain/pantry_item.dart';
import '../domain/place.dart';
import '../providers.dart';
import '../sync/engine/sync_scheduler.dart';
import '../sync/rules/operation_validators.dart';
import '../sync/rules/state.dart';
import 'pantry_view.dart';

const _uuid = Uuid();

/// The expiry given for an item.
sealed class ExpiryInput {
  const ExpiryInput();
}

/// Expires on [date]; the time of day is ignored.
class ExpiryDay extends ExpiryInput {
  const ExpiryDay(this.date);

  final DateTime date;
}

/// Expires at the end of [month] of [year]: the package prints no day.
class ExpiryMonth extends ExpiryInput {
  const ExpiryMonth(this.year, this.month);

  final int year;

  /// 1 to 12.
  final int month;
}

/// The package has no expiry.
class NoExpiry extends ExpiryInput {
  const NoExpiry();
}

/// A product not yet in the household. Fields left null are not sent.
class NewProduct {
  const NewProduct({
    this.barcode,
    required this.name,
    this.brand,
    this.packageDescription,
    this.shape,
    this.unitsPerPackage,
  });

  final String? barcode;
  final String name;
  final String? brand;
  final String? packageDescription;
  final PackageShape? shape;

  /// Pieces per package, 1 to 99, when the person was asked: 1 is sent as
  /// it is, to say it is not a multipack.
  final int? unitsPerPackage;

  Map<String, Object?> toData() => {
    if (barcode != null) 'barcode': barcode,
    'name': name,
    if (brand != null) 'brand': brand,
    if (packageDescription != null) 'package_description': packageDescription,
    if (shape != null) 'shape': shape!.assetName,
    'units_per_package': ?unitsPerPackage,
  };
}

/// A field to write: [value] replaces the current one, and null clears
/// it. A field given as null instead of a [Field] is left as it is.
class Field<T> {
  const Field(this.value);

  final T value;
}

/// Changes to a product. A field left null is not sent and stays as it is;
/// `Field(null)` clears it. The name cannot be cleared: a null [name] is
/// left out.
class ProductChanges {
  const ProductChanges({
    this.barcode,
    this.name,
    this.brand,
    this.packageDescription,
    this.shape,
    this.typicalShelfLifeDays,
    this.openedShelfLifeDays,
    this.unitsPerPackage,
  });

  final Field<String?>? barcode;
  final String? name;
  final Field<String?>? brand;
  final Field<String?>? packageDescription;

  /// `Field(null)` goes back to the shape from Open Food Facts.
  final Field<PackageShape?>? shape;
  final Field<int?>? typicalShelfLifeDays;
  final Field<int?>? openedShelfLifeDays;

  /// Pieces per package, 1 to 99. It can be changed but not cleared: left
  /// null it stays as it is.
  final int? unitsPerPackage;

  Map<String, Object?> toData() => {
    if (barcode case final f?) 'barcode': f.value,
    'name': ?name,
    if (brand case final f?) 'brand': f.value,
    if (packageDescription case final f?) 'package_description': f.value,
    if (shape case final f?) 'shape': f.value?.assetName,
    if (typicalShelfLifeDays case final f?) 'typical_shelf_life_days': f.value,
    if (openedShelfLifeDays case final f?) 'opened_shelf_life_days': f.value,
    'units_per_package': ?unitsPerPackage,
  };
}

/// The item that [source] moved to [placeId] joins: the oldest identical
/// item there (same product, expiry and counts_pieces, not opened, not
/// closed), else a new id. An opened item always moves to a new item.
String moveTarget(SyncState shown, ItemRow source, String placeId) {
  if (source.openedOn != null) return _uuid.v4();
  final candidates = [
    for (final i in shown.items)
      if (i.id != source.id &&
          i.placeId == placeId &&
          i.productId == source.productId &&
          i.expiryDate == source.expiryDate &&
          i.expiryMonthOnly == source.expiryMonthOnly &&
          i.countsPieces == source.countsPieces &&
          i.openedOn == null &&
          !i.closed)
        i,
  ]..sort(_byCreation);
  return candidates.firstOrNull?.id ?? _uuid.v4();
}

int _byCreation(ItemRow a, ItemRow b) {
  final byTime = a.createdAt.compareTo(b.createdAt);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}

String _two(int n) => n.toString().padLeft(2, '0');

String _isoDate(int year, int month, int day) =>
    '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}';

/// The `expiry_date` and `expiry_month_only` fields of [expiry].
Map<String, Object?> _expiryData(ExpiryInput expiry) => switch (expiry) {
  ExpiryDay(:final date) => {
    'expiry_date': _isoDate(date.year, date.month, date.day),
    'expiry_month_only': false,
  },
  ExpiryMonth(:final year, :final month) => {
    'expiry_date': _isoDate(year, month, 1),
    'expiry_month_only': true,
  },
  NoExpiry() => {'expiry_date': null, 'expiry_month_only': false},
};

/// The actions on the pantry of one household. Every method returns the
/// ids of the operations queued, in order, and asks for a sync soon.
/// Actions run one at a time, each on the shown state left by the one
/// before.
class PantryActions {
  PantryActions({
    required PantryStore store,
    required SyncScheduler scheduler,
    required this.householdId,
    DateTime Function() clock = DateTime.now,
  }) : _store = store,
       _scheduler = scheduler,
       _clock = clock;

  final PantryStore _store;
  final SyncScheduler _scheduler;
  final DateTime Function() _clock;
  final String householdId;

  Future<void> _last = Future.value();

  Future<List<String>> consume(PantryItem row, int count) =>
      _take('item.consume', row, count);

  Future<List<String>> discard(PantryItem row, int count) =>
      _take('item.discard', row, count);

  Future<List<String>> remove(PantryItem row, int count) =>
      _take('item.remove', row, count);

  /// Adds [count] packages to the item of [row] (its oldest one): an
  /// `item.add` on the existing item id. Expiry and `counts_pieces` are left
  /// out, the item keeps its own.
  Future<List<String>> addToItem(PantryItem row, int count) =>
      _serial(() async {
        if (count < 1) {
          throw ArgumentError.value(count, 'count', 'must be at least 1');
        }
        return _queue([
          _operation('item.add', {
            'item_id': row.id,
            'product_id': row.productId,
            'place_id': row.placeId,
            'count': count,
          }),
        ]);
      });

  /// Opens one package of [row] today, in the time zone of the account.
  /// [shelfLifeDays] is how long it keeps once opened; null leaves the one
  /// of the product.
  Future<List<String>> open(PantryItem row, {required int? shelfLifeDays}) =>
      _serial(() async {
        if (row.opened) throw StateError('The package is already opened');
        final today = await _today();
        return _queue([
          _operation('item.open', {
            'item_id': row.id,
            'new_item_id': _uuid.v4(),
            'opened_on': today,
            'opened_shelf_life_days': ?shelfLifeDays,
          }),
        ]);
      });

  /// Moves [count] packages of [row] to [placeId], joining an identical
  /// item there if there is one.
  Future<List<String>> move(PantryItem row, int count, String placeId) =>
      _serial(() async {
        _checkCount(row, count);
        if (placeId == row.placeId) {
          throw ArgumentError.value(placeId, 'placeId', 'the row is there');
        }
        final shown = await _shown();
        if (!shown.places.any((p) => p.id == placeId)) {
          throw StateError('Unknown place $placeId');
        }
        final source = shown.items.where((i) => i.id == row.id).firstOrNull;
        if (source == null) throw StateError('Unknown item ${row.id}');
        return _queue([
          _operation('item.move', {
            'item_id': row.id,
            'count': count,
            'place_id': placeId,
            'target_item_id': moveTarget(shown, source, placeId),
          }),
        ]);
      });

  /// Changes the expiry or the opening of every item of [row], one
  /// `item.update` each, oldest first. Fields left null are not sent;
  /// `Field(null)` clears the shelf life once opened. With no field, nothing
  /// is queued.
  Future<List<String>> updateItem(
    PantryItem row, {
    ExpiryInput? expiry,
    String? openedOn,
    Field<int?>? openedShelfLifeDays,
  }) => _serial(() async {
    final data = {
      if (expiry != null) ..._expiryData(expiry),
      'opened_on': ?openedOn,
      if (openedShelfLifeDays case final f?) 'opened_shelf_life_days': f.value,
    };
    if (data.isEmpty) return const [];
    return _queue([
      for (final itemId in row.itemIds)
        _operation('item.update', {'item_id': itemId, ...data}),
    ]);
  });

  /// Changes a product; with no change, nothing is queued.
  Future<List<String>> updateProduct(
    String productId,
    ProductChanges changes,
  ) => _serial(() async {
    final data = changes.toData();
    if (data.isEmpty) return const [];
    return _queue([
      _operation('product.update', {'product_id': productId, ...data}),
    ]);
  });

  /// Adds [count] packages of a product of the household. A product of
  /// [unitsPerPackage] 2 or more is a multipack: it is added as that many
  /// pieces per package, counted as pieces. With [updateProductUnits] the
  /// product is first given [unitsPerPackage] (1 to 99), in the same queue.
  Future<List<String>> addItem({
    required String productId,
    required String placeId,
    required int count,
    ExpiryInput? expiry,
    int? unitsPerPackage,
    bool updateProductUnits = false,
  }) => _serial(() async {
    if (updateProductUnits && unitsPerPackage == null) {
      throw ArgumentError.value(
        unitsPerPackage,
        'unitsPerPackage',
        'needed to update the product',
      );
    }
    return _queue([
      if (updateProductUnits)
        _operation('product.update', {
          'product_id': productId,
          'units_per_package': unitsPerPackage,
        }),
      _itemAdd(productId, placeId, count, expiry, unitsPerPackage),
    ]);
  });

  /// Creates [product] and adds [count] packages of it, as pieces when
  /// the product says it holds 2 or more of them.
  Future<List<String>> addNewProduct(
    NewProduct product, {
    required String placeId,
    required int count,
    ExpiryInput? expiry,
  }) => _serial(() async {
    final productId = _uuid.v4();
    return _queue([
      _operation('product.create', {
        'product_id': productId,
        ...product.toData(),
      }),
      _itemAdd(productId, placeId, count, expiry, product.unitsPerPackage),
    ]);
  });

  /// Splits every item of [row] into pieces, [unitsPerPackage] (2 to 99)
  /// for each package: the number the person saw when asked to confirm,
  /// whatever the product says by now. One `item.split` per item, each with
  /// a new item id for the pieces of an opened package that stay closed.
  /// The items are those of the row in the shown state at that moment.
  /// Throws a [StateError] when the row is gone or already counts pieces.
  Future<List<String>> split(PantryItem row, int unitsPerPackage) =>
      _serial(() async {
        if (unitsPerPackage < 2 || unitsPerPackage > 99) {
          throw ArgumentError.value(
            unitsPerPackage,
            'unitsPerPackage',
            'must be 2 to 99',
          );
        }
        // The row as it is now: an identical item that joined it while the
        // person was confirming is split too.
        final view = pantryView(await _shown());
        final current = followRow(view.items, row);
        if (current == null) throw StateError('The row is gone');
        if (current.countsPieces) throw StateError('The row is already split');
        return _queue([
          for (final itemId in current.itemIds)
            _operation('item.split', {
              'item_id': itemId,
              'units_per_package': unitsPerPackage,
              'new_item_id': _uuid.v4(),
            }),
        ]);
      });

  /// Creates a place after the last one.
  Future<List<String>> createPlace(String name, PlaceType type) =>
      _serial(() async {
        final shown = await _shown();
        final last = shown.places.fold<int?>(
          null,
          (max, p) => max == null || p.position > max ? p.position : max,
        );
        return _queue([
          _operation('place.create', {
            'place_id': _uuid.v4(),
            'name': name,
            'type': type.name,
            'position': last == null ? 0 : last + 1,
          }),
        ]);
      });

  /// Changes a place. Fields left null are not sent; with none, nothing is
  /// queued.
  Future<List<String>> updatePlace(
    String placeId, {
    String? name,
    PlaceType? type,
    int? position,
  }) => _serial(() async {
    final data = {'name': ?name, 'type': ?type?.name, 'position': ?position};
    if (data.isEmpty) return const [];
    return _queue([
      _operation('place.update', {'place_id': placeId, ...data}),
    ]);
  });

  /// Gives places new positions, one `place.update` each, in the order of
  /// [positions], all queued together.
  Future<List<String>> reorderPlaces(
    Map<String, int> positions,
  ) => _serial(() async {
    if (positions.isEmpty) return const [];
    return _queue([
      for (final MapEntry(key: placeId, value: position) in positions.entries)
        _operation('place.update', {'place_id': placeId, 'position': position}),
    ]);
  });

  /// Deletes an empty place. Throws a [StateError] if the shown state has
  /// items in it.
  Future<List<String>> deletePlace(String placeId) => _serial(() async {
    final shown = await _shown();
    if (shown.items.any((i) => i.placeId == placeId && !i.closed)) {
      throw StateError('The place $placeId is not empty');
    }
    return _queue([
      _operation('place.delete', {'place_id': placeId}),
    ]);
  });

  Future<List<String>> _take(String type, PantryItem row, int count) =>
      _serial(() async {
        _checkCount(row, count);
        return _queue([
          _operation(type, {'item_id': row.id, 'count': count}),
        ]);
      });

  void _checkCount(PantryItem row, int count) {
    if (count < 1 || count > row.count) {
      throw ArgumentError.value(count, 'count', 'must be 1 to ${row.count}');
    }
  }

  PendingOperation _itemAdd(
    String productId,
    String placeId,
    int count,
    ExpiryInput? expiry,
    int? unitsPerPackage,
  ) {
    if (count < 1) {
      throw ArgumentError.value(count, 'count', 'must be at least 1');
    }
    final multipack = unitsPerPackage != null && unitsPerPackage >= 2;
    return _operation('item.add', {
      'item_id': _uuid.v4(),
      'product_id': productId,
      'place_id': placeId,
      'count': multipack ? count * unitsPerPackage : count,
      if (expiry != null) ..._expiryData(expiry),
      if (multipack) 'counts_pieces': true,
    });
  }

  PendingOperation _operation(String type, Map<String, Object?> data) {
    final utc = _clock().toUtc();
    final millis = DateTime.fromMillisecondsSinceEpoch(
      utc.millisecondsSinceEpoch,
      isUtc: true,
    );
    return PendingOperation(
      id: _uuid.v4(),
      type: type,
      occurredAt: millis.toIso8601String(),
      data: data,
    );
  }

  /// Checks every operation against the contract, then queues them in
  /// order, together, and asks for a sync. An operation the contract
  /// refuses is a mistake of the caller: nothing is queued and an
  /// [ArgumentError] is thrown. If the queue cannot store one of them, none
  /// is stored.
  Future<List<String>> _queue(List<PendingOperation> ops) async {
    for (final op in ops) {
      final valid = operationValidators[op.type]?.call(op.toJson()) ?? false;
      if (!valid) {
        throw ArgumentError.value(op.toJson(), 'operation', 'not valid');
      }
    }
    await _store.enqueueAll(householdId, ops);
    _scheduler.requestSoon(householdId);
    return [for (final op in ops) op.id];
  }

  Future<SyncState> _shown() async {
    final (:server, :queue) = await _store.stateAndQueue(householdId);
    return shownState(server, queue, now: _clock().toUtc().toIso8601String());
  }

  /// Today in the time zone of the account, as `YYYY-MM-DD`; on the phone
  /// before the settings are stored.
  Future<String> _today() async {
    final settings = await _store.watchSettings().first;
    final now = nowIn(settings?.timezone ?? '', _clock());
    return _isoDate(now.year, now.month, now.day);
  }

  /// Runs [action] after the actions before it have ended.
  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _last.then((_) => action());
    _last = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

/// The actions on the pantry of the active household. Throws a
/// [StateError] when there is no active household.
final pantryActionsProvider = Provider<PantryActions>((ref) {
  final household = ref.watch(activeHouseholdProvider).valueOrNull;
  if (household == null) throw StateError('No active household');
  return PantryActions(
    store: ref.watch(pantryStoreProvider),
    scheduler: ref.watch(syncSchedulerProvider),
    householdId: household.id,
    clock: ref.watch(clockProvider),
  );
});
