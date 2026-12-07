enum PackageShape {
  jar,
  bottle,
  can,
  box,
  carton,
  bag,
  tray,
  eggCarton,
  generic;

  /// File-name stem of the illustration for this shape.
  String get assetName => this == eggCarton ? 'egg-carton' : name;
}

class ExpiryDate {
  const ExpiryDate(this.date, {this.monthOnly = false});

  final DateTime date;
  final bool monthOnly;

  /// Calendar day on which the product expires, without time of day.
  /// Month-only dates expire on the last day of that month.
  DateTime get effectiveDate => monthOnly
      ? DateTime(date.year, date.month + 1, 0)
      : DateTime(date.year, date.month, date.day);
}

class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.placeId,
    required this.shape,
    this.expiry,
    this.quantity,
    this.count = 1,
  });

  final String id;
  final String name;
  final String placeId;
  final PackageShape shape;
  final ExpiryDate? expiry;
  final String? quantity;

  /// Packages in the row: identical items are shown as one.
  final int count;
}
