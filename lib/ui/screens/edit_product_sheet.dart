import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pantry_item.dart';
import '../../domain/shelf_life.dart';
import '../../l10n/app_localizations.dart';
import '../../pantry/actions.dart';
import '../../pantry/pantry_view.dart';
import '../../pantry/piece_name.dart';
import '../../sync/rules/barcode.dart';
import '../../sync/rules/operation_validators.dart';
import '../../sync/rules/state.dart';
import '../theme/comelo_theme.dart';
import '../widgets/count_stepper.dart';
import '../widgets/item_sheet.dart';
import '../widgets/note_field.dart';
import '../widgets/paper_sheet.dart';
import '../widgets/shape_picker.dart';
import '../widgets/sheet_state.dart';

/// Opens the form of the product [productId], which applies to all its
/// packages.
Future<void> showEditProductSheet(BuildContext context, String productId) =>
    showPaperSheet<void>(
      context,
      (context) => EditProductSheet(productId: productId),
    );

/// The form of a product: its name, brand, package, barcode, how long it
/// keeps and the shape it is drawn with. Saving sends only what changed;
/// the sheet closes if the product goes away meanwhile.
class EditProductSheet extends ConsumerStatefulWidget {
  const EditProductSheet({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<EditProductSheet> createState() => _EditProductSheetState();
}

PackageShape _shapeOf(String assetName) => PackageShape.values.firstWhere(
  (s) => s.assetName == assetName,
  orElse: () => PackageShape.generic,
);

/// The text of an optional field: null when empty.
String? _optional(TextEditingController controller) {
  final text = controller.text.trim();
  return text.isEmpty ? null : text;
}

/// A field checked before saving: the value to send, or the error to show.
typedef _Checked<T> = ({T value, String? error});

class _EditProductSheetState extends ConsumerState<EditProductSheet>
    with SheetState<EditProductSheet> {
  ProductRow? _start;
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _package = TextEditingController();
  final _barcode = TextEditingController();
  final _typicalDays = TextEditingController();
  final _openedDays = TextEditingController();

  /// The pieces per package; starts from the product's, or 1 while it has
  /// none.
  int _units = 1;

  /// Whether the person moved the counter: only then are pieces sent.
  bool _unitsTouched = false;

  /// The shape picked; null while the one of the product stands.
  PackageShape? _shape;
  bool _showErrors = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _brand,
      _package,
      _barcode,
      _typicalDays,
      _openedDays,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _startFrom(ProductRow product) {
    _start = product;
    _name.text = product.name ?? '';
    _brand.text = product.brand ?? '';
    _package.text = product.packageDescription ?? '';
    _barcode.text = product.barcode ?? '';
    _typicalDays.text = product.typicalShelfLifeDays?.toString() ?? '';
    _openedDays.text = product.openedShelfLifeDays?.toString() ?? '';
    _units = product.unitsPerPackage ?? 1;
  }

  _Checked<String> _checkName(AppLocalizations l10n) {
    final name = _name.text.trim();
    if (name.isEmpty) return (value: name, error: l10n.nameRequired);
    return (
      value: name,
      error: isValidProductField('name', name) ? null : l10n.textTooLong,
    );
  }

  _Checked<String?> _checkText(
    AppLocalizations l10n,
    TextEditingController controller,
    String field,
  ) {
    final text = _optional(controller);
    return (
      value: text,
      error: isValidProductField(field, text) ? null : l10n.textTooLong,
    );
  }

  _Checked<String?> _checkBarcode(AppLocalizations l10n) {
    final code = _optional(_barcode);
    if (code == null) return (value: null, error: null);
    if (isRestrictedBarcode(code)) {
      return (value: null, error: l10n.barcodeRestricted);
    }
    final normalized = normalizeBarcode(code);
    if (normalized == null || !isValidProductField('barcode', normalized)) {
      return (value: null, error: l10n.barcodeInvalid);
    }
    return (value: normalized, error: null);
  }

  _Checked<int?> _checkDays(
    AppLocalizations l10n,
    TextEditingController controller,
  ) {
    final days = parseShelfLifeDays(controller.text);
    return (
      value: days.days,
      error: days.valid ? null : l10n.shelfLifeDaysRange(maxShelfLifeDays),
    );
  }

  Future<void> _save() async {
    final start = _start;
    if (start == null || busy) return;
    final l10n = AppLocalizations.of(context)!;
    final name = _checkName(l10n);
    final brand = _checkText(l10n, _brand, 'brand');
    final package = _checkText(l10n, _package, 'package_description');
    final barcode = _checkBarcode(l10n);
    final typical = _checkDays(l10n, _typicalDays);
    final opened = _checkDays(l10n, _openedDays);
    final errors = [
      name.error,
      brand.error,
      package.error,
      barcode.error,
      typical.error,
      opened.error,
    ];
    if (errors.any((e) => e != null)) {
      setState(() => _showErrors = true);
      return;
    }

    Field<T>? changed<T>(T value, T was) => value == was ? null : Field(value);
    final shape = _shape;
    final changes = ProductChanges(
      name: name.value == start.name ? null : name.value,
      brand: changed(brand.value, start.brand),
      packageDescription: changed(package.value, start.packageDescription),
      barcode: changed(barcode.value, start.barcode),
      typicalShelfLifeDays: changed(typical.value, start.typicalShelfLifeDays),
      openedShelfLifeDays: changed(opened.value, start.openedShelfLifeDays),
      unitsPerPackage: _unitsTouched && _units != start.unitsPerPackage
          ? _units
          : null,
      shape: shape == null || shape.assetName == start.shape
          ? null
          : Field(shape),
    );
    final outcome = await runAction((a) => a.updateProduct(start.id, changes));
    // After an unexpected failure the form stays, usable again.
    if (outcome != SheetActionOutcome.failed) closeSheet();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final householdId = watchHouseholdId();
    final shown = householdId == null
        ? null
        : ref.watch(shownStateProvider(householdId)).valueOrNull;
    final product = shown?.products
        .where((p) => p.id == widget.productId)
        .firstOrNull;
    if (shown != null && product == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => closeSheet());
    }
    if (_start == null && product != null) _startFrom(product);
    final start = _start;
    final enabled = !busy;
    String? error(_Checked<Object?> checked) =>
        _showErrors ? checked.error : null;

    return PaperSheet(
      children: [
        SheetTitle(l10n.editProductTitle),
        if (start != null) ...[
          const SizedBox(height: 4),
          Text(
            l10n.editProductLead(start.name ?? start.barcode ?? ''),
            style: bodyStyle(color: context.palette.inkMuted),
          ),
          const SizedBox(height: 14),
          NoteField(
            label: l10n.productName,
            controller: _name,
            error: error(_checkName(l10n)),
            onChanged: _refresh,
          ),
          const SizedBox(height: 12),
          SheetPair(
            stretch: false,
            first: NoteField(
              label: l10n.productBrand,
              controller: _brand,
              error: error(_checkText(l10n, _brand, 'brand')),
              onChanged: _refresh,
            ),
            second: NoteField(
              label: l10n.productPackage,
              controller: _package,
              placeholder: l10n.productPackagePlaceholder,
              error: error(_checkText(l10n, _package, 'package_description')),
              onChanged: _refresh,
            ),
          ),
          const SizedBox(height: 12),
          NoteField(
            label: l10n.productBarcode,
            controller: _barcode,
            keyboardType: TextInputType.number,
            error: error(_checkBarcode(l10n)),
            onChanged: _refresh,
          ),
          const SizedBox(height: 12),
          SheetPair(
            stretch: false,
            first: NoteField(
              label: l10n.keepsClosedDaysLabel,
              controller: _typicalDays,
              keyboardType: TextInputType.number,
              error: error(_checkDays(l10n, _typicalDays)),
              onChanged: _refresh,
            ),
            second: NoteField(
              label: l10n.keepsOpenedDaysLabel,
              controller: _openedDays,
              keyboardType: TextInputType.number,
              error: error(_checkDays(l10n, _openedDays)),
              onChanged: _refresh,
            ),
          ),
          const SizedBox(height: 12),
          CountStepper(
            keyPrefix: 'units',
            value: _units,
            max: 99,
            showMax: false,
            label: l10n.piecesPerPack(
              capitalized(piecesOf(l10n, _shapeNow(start))),
            ),
            onChanged: (value) => setState(() {
              _units = value;
              _unitsTouched = true;
            }),
          ),
          const SizedBox(height: 4),
          SheetHint(l10n.piecesPerPackageEditHint),
          const SizedBox(height: 14),
          SheetLabel(l10n.packageShape),
          const SizedBox(height: 8),
          ShapePicker(
            selected: _shapeNow(start),
            onChanged: (shape) => setState(() => _shape = shape),
          ),
          const SizedBox(height: 18),
          SheetPair(
            first: ComeloRaisedButton(
              label: l10n.cancel,
              onPressed: enabled ? closeSheet : null,
            ),
            second: ComeloRaisedButton(
              label: l10n.save,
              primary: true,
              onPressed: enabled ? _save : null,
            ),
          ),
        ],
      ],
    );
  }

  /// The shape the product has in the sheet right now, which names its
  /// pieces.
  PackageShape _shapeNow(ProductRow start) =>
      _shape ?? _shapeOf(start.resolvedShape);

  void _refresh(String _) {
    if (_showErrors) setState(() {});
  }
}
