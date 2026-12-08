// Barcode rule, mirrors normalizeBarcode in tools/sync-reference.mjs of
// Comelo-Shared (cases in api/fixtures/barcodes.json).

final _digits = RegExp(r'^\d+$');

bool _hasValidFormat(String code) =>
    _digits.hasMatch(code) &&
    (code.length == 8 || code.length == 12 || code.length == 13);

/// The scanned [code] as EAN-13 (padded with zeros), or null when it is not
/// 8, 12 or 13 digits. Restricted codes are normalized too: see
/// [isRestrictedBarcode]. EAN-8 codes (store brands included) are never
/// restricted.
String? normalizeBarcode(String code) =>
    _hasValidFormat(code) ? code.padLeft(13, '0') : null;

/// Whether the scanned [code] is an in-store or restricted-circulation code,
/// which does not identify a product. False for codes that are not valid and
/// for every 8-digit code: store-brand EAN-8 codes are looked up like any
/// other.
///
/// Takes the code as scanned, not normalized: the padding of an 8-digit code
/// would otherwise look like a restricted prefix.
bool isRestrictedBarcode(String code) {
  if (!_hasValidFormat(code) || code.length == 8) return false;
  final prefix = int.parse(code.padLeft(13, '0').substring(0, 2));
  return prefix == 2 || prefix == 4 || (prefix >= 20 && prefix <= 29);
}
