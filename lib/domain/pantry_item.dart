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

  /// The shape with the file-name stem [assetName]; generic when [stem] is
  /// null or unknown.
  static PackageShape fromAsset(String? stem) =>
      values.firstWhere((s) => s.assetName == stem, orElse: () => generic);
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
    required this.productId,
    required this.itemIds,
    required this.name,
    required this.placeId,
    required this.shape,
    this.brand,
    this.expiry,
    this.quantity,
    this.packageDescription,
    this.count = 1,
    this.opened = false,
    this.countsPieces = false,
  });

  /// The oldest item of the row: the one the actions on the row act on.
  final String id;

  final String productId;

  /// The identical items of the row, oldest first; [id] is the first.
  final List<String> itemIds;

  final String name;

  /// The brand of the product, written after the name; null when it has none.
  final String? brand;

  final String placeId;
  final PackageShape shape;
  final ExpiryDate? expiry;
  final String? quantity;

  /// The quantity written on the package of the product ("4 x 125 g").
  final String? packageDescription;

  /// Packages in the row: identical items are shown as one.
  final int count;

  /// Whether the package is opened: an opened item is a row of its own.
  final bool opened;

  /// Whether [count] is of pieces (jars, bottles) instead of packages: the
  /// item was added as a multipack or split into pieces.
  final bool countsPieces;
}
