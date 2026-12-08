// Reads "N x Q" out of a package description ("2 x 125 g"): a port of
// packageUnits in tools/package-quantity.mjs of Comelo-Shared, checked
// against api/fixtures/package-quantities.json.

// Digits are ASCII only, as \d is in the reference: other numerals are not
// digits here.
final _quantity = RegExp(
  r'(?<![0-9.,]|[xX×*]\s*)([0-9]+)\s*[xX×*]\s*([0-9]+(?:[.,][0-9]+)?)'
  r'(?:\s*(kg|mg|ml|cl|dl|lt|gr|g|l))?(?!\p{L})(?!\s*[xX×*]\s*[0-9])',
  caseSensitive: false,
  unicode: true,
);

/// The number of units and the quantity of one unit in [text] ("2 x 125 g"
/// gives 2 and "125 g"), or nulls when [text] holds no single "N x Q" with
/// N from 2 to 99. Two different "N x Q" in the text are ambiguous: nulls.
({int? units, String? unitQuantity}) packageUnits(String? text) {
  if (text == null) return (units: null, unitQuantity: null);
  final found = <String, ({int units, String unitQuantity})>{};
  for (final m in _quantity.allMatches(text)) {
    // A run of digits too long for an int is out of range, as in the reference.
    final units = int.tryParse(m[1]!);
    if (units == null || units < 2 || units > 99) continue;
    final unit = m[3];
    final unitQuantity = unit == null ? m[2]! : '${m[2]} $unit';
    found.putIfAbsent('$units ${unitQuantity.toLowerCase()}', () {
      return (units: units, unitQuantity: unitQuantity);
    });
  }
  if (found.length != 1) return (units: null, unitQuantity: null);
  final only = found.values.single;
  return (units: only.units, unitQuantity: only.unitQuantity);
}
