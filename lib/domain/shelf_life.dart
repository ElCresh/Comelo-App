/// The fewest days a product keeps, closed or once opened.
const int minShelfLifeDays = 1;

/// The most days a product keeps, closed or once opened, as typed on the
/// phone: ten years.
const int maxShelfLifeDays = 3650;

/// The days typed in a shelf-life field: [days] is null for an empty
/// field, and [valid] is false for text that is not a whole number from
/// [minShelfLifeDays] to [maxShelfLifeDays].
typedef ShelfLifeText = ({int? days, bool valid});

final _digits = RegExp(r'^\d+$');

/// Reads the shelf-life days typed in a field.
ShelfLifeText parseShelfLifeDays(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return (days: null, valid: true);
  if (!_digits.hasMatch(trimmed) || trimmed.length > 9) {
    return (days: null, valid: false);
  }
  final days = int.parse(trimmed);
  if (days < minShelfLifeDays || days > maxShelfLifeDays) {
    return (days: null, valid: false);
  }
  return (days: days, valid: true);
}

/// [days] brought within the bounds, so a date computed from a value out
/// of range (written by another client) still exists.
int clampShelfLifeDays(int days) =>
    days.clamp(minShelfLifeDays, maxShelfLifeDays);
