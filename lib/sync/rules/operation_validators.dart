// Validators of the typed operations of the API contract (`Operation` and
// the `*Operation` / `*Data` schemas of api/openapi.yaml in Comelo-Shared).
// sync-reference.mjs compiles the same schemas with ajv and ajv-formats; the
// checks below keep their semantics: integers may be integral doubles,
// string lengths count code points, and formats follow ajv-formats (full).

typedef _Check = bool Function(Object? value);

const _placeTypes = {'fridge', 'freezer', 'pantry', 'other'};
const _shapes = {
  'jar',
  'bottle',
  'can',
  'box',
  'carton',
  'bag',
  'tray',
  'egg-carton',
  'generic',
};

final _uuid = RegExp(
  r'^(?:urn:uuid:)?[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$',
  caseSensitive: false,
);
final _date = RegExp(r'^(\d\d\d\d)-(\d\d)-(\d\d)$');
final _time = RegExp(
  r'^(\d\d):(\d\d):(\d\d(?:\.\d+)?)(z|([+-])(\d\d)(?::?(\d\d))?)?$',
  caseSensitive: false,
);
final _dateTimeSeparator = RegExp(r't|\s', caseSensitive: false);
const _daysInMonth = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

bool _isLeapYear(int year) =>
    year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

bool _isDate(String value) {
  final m = _date.firstMatch(value);
  if (m == null) return false;
  final year = int.parse(m[1]!);
  final month = int.parse(m[2]!);
  final day = int.parse(m[3]!);
  return month >= 1 &&
      month <= 12 &&
      day >= 1 &&
      day <= (month == 2 && _isLeapYear(year) ? 29 : _daysInMonth[month]);
}

// RFC 3339 time with a required time zone, as `time` in ajv-formats.
bool _isTime(String value) {
  final m = _time.firstMatch(value);
  if (m == null) return false;
  final hour = int.parse(m[1]!);
  final minute = int.parse(m[2]!);
  final second = double.parse(m[3]!);
  final zone = m[4];
  final sign = m[5] == '-' ? -1 : 1;
  final zoneHour = int.parse(m[6] ?? '0');
  final zoneMinute = int.parse(m[7] ?? '0');
  if (zoneHour > 23 || zoneMinute > 59 || zone == null) return false;
  if (hour <= 23 && minute <= 59 && second < 60) return true;
  // Leap second.
  final utcMinute = minute - zoneMinute * sign;
  final utcHour = hour - zoneHour * sign - (utcMinute < 0 ? 1 : 0);
  return (utcHour == 23 || utcHour == -1) &&
      (utcMinute == 59 || utcMinute == -1) &&
      second < 61;
}

bool _isDateTime(String value) {
  final parts = value.split(_dateTimeSeparator);
  return parts.length == 2 && _isDate(parts[0]) && _isTime(parts[1]);
}

bool _isInteger(Object? value) =>
    value is int ||
    (value is double && value.isFinite && value == value.truncateToDouble());

// Schema keywords, as checks on one value.

_Check _string({
  int? minLength,
  int? maxLength,
  bool Function(String)? format,
}) => (value) {
  if (value is! String) return false;
  final length = value.runes.length;
  if (minLength != null && length < minLength) return false;
  if (maxLength != null && length > maxLength) return false;
  return format == null || format(value);
};

_Check _integer({int? minimum, int? maximum}) =>
    (value) =>
        _isInteger(value) &&
        (minimum == null || (value as num) >= minimum) &&
        (maximum == null || (value as num) <= maximum);

bool _boolean(Object? value) => value is bool;

_Check _oneOf(Set<String> values) =>
    (value) => value is String && values.contains(value);

_Check _const(String value) =>
    (v) => v == value;

_Check _nullable(_Check check) =>
    (value) => value == null || check(value);

final _uuidString = _string(format: _uuid.hasMatch);
final _dateString = _string(format: _isDate);

/// `type: object` with `required` and `additionalProperties: false`.
_Check _object(
  Map<String, _Check> properties, {
  List<String> required = const [],
  bool Function(Map<Object?, Object?>)? also,
}) => (value) {
  if (value is! Map) return false;
  for (final key in value.keys) {
    if (key is! String || !properties.containsKey(key)) return false;
  }
  for (final key in required) {
    if (!value.containsKey(key)) return false;
  }
  for (final entry in properties.entries) {
    if (value.containsKey(entry.key) && !entry.value(value[entry.key])) {
      return false;
    }
  }
  return also == null || also(value);
};

/// The `not` of ItemAddData and ItemUpdateData: a month-only expiry needs a
/// date.
bool _monthOnlyHasDate(Map<Object?, Object?> data) =>
    !(data['expiry_month_only'] == true && data['expiry_date'] is! String);

/// `dependentRequired` of ItemUpdateData: `expiry_date` and
/// `expiry_month_only` are sent together.
bool _expiryFieldsTogether(Map<Object?, Object?> data) =>
    data.containsKey('expiry_date') == data.containsKey('expiry_month_only');

// The *Data schemas.

final _placeCreateData = _object(
  {
    'place_id': _uuidString,
    'name': _string(minLength: 1, maxLength: 100),
    'type': _oneOf(_placeTypes),
    'position': _integer(),
  },
  required: ['place_id', 'name', 'type', 'position'],
);

final _placeFields = <String, _Check>{
  'place_id': _uuidString,
  'name': _string(minLength: 1, maxLength: 100),
  'type': _oneOf(_placeTypes),
  'position': _integer(),
};

final _placeUpdateData = _object(_placeFields, required: ['place_id']);

final _placeDeleteData = _object(
  {'place_id': _uuidString},
  required: ['place_id'],
);

final _productFields = <String, _Check>{
  'product_id': _uuidString,
  'barcode': _nullable(_string(maxLength: 64)),
  'name': _nullable(_string(minLength: 1, maxLength: 150)),
  'brand': _nullable(_string(maxLength: 100)),
  'package_description': _nullable(_string(maxLength: 50)),
  'shape': _nullable(_oneOf(_shapes)),
  'typical_shelf_life_days': _nullable(_integer(minimum: 1)),
  'opened_shelf_life_days': _nullable(_integer(minimum: 1)),
  'units_per_package': _nullable(_integer(minimum: 1, maximum: 99)),
};

final _productCreateData = _object(_productFields, required: ['product_id']);

final _productUpdateData = _object(_productFields, required: ['product_id']);

final _itemAddData = _object(
  {
    'item_id': _uuidString,
    'product_id': _uuidString,
    'place_id': _uuidString,
    'count': _integer(minimum: 1),
    'expiry_date': _nullable(_dateString),
    'expiry_month_only': _boolean,
    'counts_pieces': _boolean,
  },
  required: ['item_id', 'product_id', 'place_id', 'count'],
  also: _monthOnlyHasDate,
);

final _itemCountData = _object(
  {'item_id': _uuidString, 'count': _integer(minimum: 1)},
  required: ['item_id', 'count'],
);

final _itemOpenData = _object(
  {
    'item_id': _uuidString,
    'new_item_id': _uuidString,
    'opened_on': _dateString,
    'opened_shelf_life_days': _integer(minimum: 1),
  },
  required: ['item_id', 'new_item_id', 'opened_on'],
);

final _itemMoveData = _object(
  {
    'item_id': _uuidString,
    'count': _integer(minimum: 1),
    'place_id': _uuidString,
    'target_item_id': _uuidString,
  },
  required: ['item_id', 'count', 'place_id', 'target_item_id'],
);

final _itemSplitData = _object(
  {
    'item_id': _uuidString,
    'new_item_id': _uuidString,
    'units_per_package': _integer(minimum: 2, maximum: 99),
  },
  required: ['item_id', 'new_item_id', 'units_per_package'],
);

final _itemUpdateFields = <String, _Check>{
  'item_id': _uuidString,
  'expiry_date': _nullable(_dateString),
  'expiry_month_only': _boolean,
  'opened_on': _nullable(_dateString),
  'opened_shelf_life_days': _nullable(_integer(minimum: 1)),
};

final _itemUpdateData = _object(
  _itemUpdateFields,
  required: ['item_id'],
  also: (data) => _expiryFieldsTogether(data) && _monthOnlyHasDate(data),
);

/// The `*Operation` schema of [type] with the given `data` schema.
_Check _operation(String type, _Check data) => _object(
  {
    'id': _uuidString,
    'type': _const(type),
    'occurred_at': _string(format: _isDateTime),
    'data': data,
  },
  required: ['id', 'type', 'occurred_at', 'data'],
);

/// One validator per operation type, as the discriminator mapping of
/// `Operation`. A validator checks the whole operation, data included.
final Map<String, bool Function(Object?)> operationValidators = {
  for (final MapEntry(key: type, value: data) in {
    'place.create': _placeCreateData,
    'place.update': _placeUpdateData,
    'place.delete': _placeDeleteData,
    'product.create': _productCreateData,
    'product.update': _productUpdateData,
    'item.add': _itemAddData,
    'item.consume': _itemCountData,
    'item.discard': _itemCountData,
    'item.remove': _itemCountData,
    'item.open': _itemOpenData,
    'item.move': _itemMoveData,
    'item.split': _itemSplitData,
    'item.update': _itemUpdateData,
  }.entries)
    type: _operation(type, data),
};

/// Whether [operation] matches `Operation`: a known type whose validator
/// accepts it.
bool isValidOperation(Map<String, Object?> operation) =>
    operationValidators[operation['type']]?.call(operation) ?? false;

/// Whether [value] is valid for the field [name] of ProductUpdateData, as
/// a form checks one field before building the operation.
bool isValidProductField(String name, Object? value) =>
    _productFields[name]?.call(value) ?? false;

/// Whether [value] is valid for the field [name] of PlaceUpdateData, as
/// a form checks one field before building the operation.
bool isValidPlaceField(String name, Object? value) =>
    _placeFields[name]?.call(value) ?? false;

/// Whether [value] is valid for the field [name] of ItemUpdateData.
bool isValidItemUpdateField(String name, Object? value) =>
    _itemUpdateFields[name]?.call(value) ?? false;
