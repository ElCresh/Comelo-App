import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/pantry_item.dart';
import '../../../domain/place.dart';
import '../../../l10n/app_localizations.dart';
import '../../../pantry/actions.dart';
import '../../../pantry/pantry_view.dart';
import '../../../pantry/piece_name.dart';
import '../../../pantry/product_search.dart';
import '../../../sync/rules/operation_validators.dart';
import '../../../sync/rules/package_quantity.dart';
import '../../../sync/rules/state.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/count_stepper.dart';
import '../../widgets/expiry_field.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_field.dart';
import '../../widgets/paper_sheet.dart';
import '../../widgets/place_tag.dart';
import '../../widgets/shape_picker.dart';
import '../../widgets/sheet_state.dart';

/// The product chosen on the add screen.
sealed class AddChoice {
  const AddChoice();
}

/// A product of the household: only packages are added.
class CatalogChoice extends AddChoice {
  const CatalogChoice(this.match);

  final CatalogMatch match;
}

/// A product new to the household, created before its packages: proposed
/// by Open Food Facts, or typed [byHand] (name and brand in the form, with
/// the fields given here as the start).
class NewProductChoice extends AddChoice {
  const NewProductChoice({
    this.barcode,
    this.name,
    this.brand,
    this.packageDescription,
    this.proposedShape,
    this.proposedUnits,
    this.byHand = false,
  });

  /// As EAN-13.
  final String? barcode;
  final String? name;
  final String? brand;
  final String? packageDescription;

  /// The shape Open Food Facts derives, only drawn: the server gives it to
  /// the product once it completes it from the barcode.
  final PackageShape? proposedShape;

  /// The pieces per package read from the quantity of Open Food Facts
  /// ("4 x 125 g" gives 4): when there is one, the form asks the person to
  /// confirm it.
  final int? proposedUnits;
  final bool byHand;
}

/// Opens the form that adds packages of [choice]; answers whether they
/// were added.
Future<bool> showAddItemForm(BuildContext context, AddChoice choice) async =>
    await showPaperSheet<bool>(
      context,
      (context) => AddItemForm(choice: choice),
    ) ??
    false;

/// How many packages, their expiry and their place; for a product typed by
/// hand also its name, brand and shape.
class AddItemForm extends ConsumerStatefulWidget {
  const AddItemForm({super.key, required this.choice});

  final AddChoice choice;

  @override
  ConsumerState<AddItemForm> createState() => _AddItemFormState();
}

/// The text of a field: null when empty.
String? _optional(TextEditingController controller) {
  final text = controller.text.trim();
  return text.isEmpty ? null : text;
}

class _AddItemFormState extends ConsumerState<AddItemForm>
    with SheetState<AddItemForm> {
  late final _name = TextEditingController(text: _newChoice?.name ?? '');
  late final _brand = TextEditingController(text: _newChoice?.brand ?? '');
  int _count = 1;

  /// The pieces in each package, when [_unitsShown].
  late int _units = _startingUnits ?? 1;

  /// Whether the pieces in each package are asked: from the start for a
  /// multipack or a proposal, else once the person says it is a multipack.
  late bool _unitsShown = _startingUnits != null;

  /// Whether the person changed the pieces in each package.
  bool _unitsTouched = false;

  /// Whether the pieces were asked because the person said it is a
  /// multipack: then the catalogue product is always given them.
  bool _unitsByLink = false;
  ExpiryInput? _expiry;

  /// The place chosen; null until the shown state gives the proposed one.
  String? _placeId;

  /// The shape picked by hand; null leaves it to the server.
  PackageShape? _shape;
  bool _showErrors = false;

  NewProductChoice? get _newChoice => switch (widget.choice) {
    final NewProductChoice c => c,
    CatalogChoice() => null,
  };

  bool get _byHand => _newChoice?.byHand ?? false;

  /// The pieces in each package the form starts from: those of a
  /// catalogue multipack, or those proposed for a new product; null when
  /// the form does not ask them at first.
  int? get _startingUnits => switch (widget.choice) {
    CatalogChoice(:final match) =>
      (match.unitsPerPackage ?? 0) >= 2 ? match.unitsPerPackage : null,
    final NewProductChoice c => c.proposedUnits,
  };

  /// The quantity written on the package of the product being added.
  String? get _packageDescription => switch (widget.choice) {
    CatalogChoice(:final match) => match.packageDescription,
    final NewProductChoice c => c.packageDescription,
  };

  /// The shape the product is drawn with, which names its pieces.
  PackageShape get _pieceShape => switch (widget.choice) {
    CatalogChoice(:final match) => match.shape,
    final NewProductChoice c =>
      _shape ?? c.proposedShape ?? PackageShape.generic,
  };

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    super.dispose();
  }

  String? _nameError(AppLocalizations l10n) {
    if (!_byHand) return null;
    final name = _name.text.trim();
    if (name.isEmpty) return l10n.nameRequired;
    return isValidProductField('name', name) ? null : l10n.textTooLong;
  }

  String? _brandError(AppLocalizations l10n) {
    if (!_byHand) return null;
    return isValidProductField('brand', _optional(_brand))
        ? null
        : l10n.textTooLong;
  }

  /// "Adds 8 jars of 125 g": what the counters add for a multipack, null
  /// for anything else.
  String? _total(AppLocalizations l10n) {
    if (!_unitsShown || _units < 2) return null;
    return l10n.addTotal(
      pieceAmountOf(
        l10n,
        _pieceShape,
        _count * _units,
        packageUnits(_packageDescription).unitQuantity,
      ),
    );
  }

  void _askUnits() => setState(() {
    _unitsShown = true;
    _unitsTouched = true;
    _unitsByLink = true;
    _units = 1;
  });

  Future<void> _add() async {
    final placeId = _placeId;
    if (busy || placeId == null) return;
    final l10n = AppLocalizations.of(context)!;
    final expiry = _expiry;
    if (expiry == null ||
        _nameError(l10n) != null ||
        _brandError(l10n) != null) {
      setState(() => _showErrors = true);
      return;
    }
    final outcome = await runAction((actions) async {
      switch (widget.choice) {
        case CatalogChoice(:final match):
          await actions.addItem(
            productId: match.productId,
            placeId: placeId,
            count: _count,
            expiry: expiry,
            unitsPerPackage: _unitsShown ? _units : match.unitsPerPackage,
            // Changed pieces apply to what is added from now on; untouched
            // ones leave the product as it is.
            updateProductUnits:
                _unitsByLink ||
                (_unitsShown &&
                    _unitsTouched &&
                    _units != match.unitsPerPackage),
          );
        case final NewProductChoice c:
          await actions.addNewProduct(
            NewProduct(
              barcode: c.barcode,
              name: _byHand ? _name.text.trim() : c.name!,
              brand: _byHand ? _optional(_brand) : c.brand,
              packageDescription: c.packageDescription,
              shape: _shape,
              unitsPerPackage: _unitsShown ? _units : null,
            ),
            placeId: placeId,
            count: _count,
            expiry: expiry,
          );
      }
    });
    switch (outcome) {
      case SheetActionOutcome.done:
        closeSheet(true);
      case SheetActionOutcome.invalid:
        // The household is gone meanwhile; there is nothing to add to.
        closeSheet(false);
      case SheetActionOutcome.failed || SheetActionOutcome.skipped:
        // The form stays, usable again.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final householdId = watchHouseholdId();
    final shown = householdId == null
        ? null
        : ref.watch(shownStateProvider(householdId)).valueOrNull;
    final places = shown == null ? const <Place>[] : pantryView(shown).places;
    if (shown != null && _placeId == null && places.isNotEmpty) {
      _placeId = _proposed(shown, places);
    }
    final enabled = !busy;
    final choice = widget.choice;
    final barcode = _newChoice?.barcode;
    final total = _total(l10n);

    return PaperSheet(
      children: [
        _Heading(choice: choice, shape: _shape),
        if (barcode != null) ...[
          const SizedBox(height: 2),
          SheetHint(l10n.addBarcodeHeader(barcode)),
        ],
        if (_byHand) ...[
          const SizedBox(height: 14),
          NoteField(
            label: l10n.productName,
            controller: _name,
            error: _showErrors ? _nameError(l10n) : null,
            onChanged: _refresh,
          ),
          const SizedBox(height: 12),
          NoteField(
            label: l10n.productBrand,
            controller: _brand,
            error: _showErrors ? _brandError(l10n) : null,
            onChanged: _refresh,
          ),
          const SizedBox(height: 14),
          SheetLabel(l10n.packageShape),
          const SizedBox(height: 8),
          ShapePicker(
            selected:
                _shape ?? _newChoice?.proposedShape ?? PackageShape.generic,
            onChanged: (shape) => setState(() => _shape = shape),
          ),
        ],
        const SizedBox(height: 16),
        CountStepper(
          value: _count,
          max: null,
          label: _unitsShown ? l10n.addPackages : l10n.addHowMany,
          onChanged: (value) => setState(() => _count = value),
        ),
        if (_unitsShown) ...[
          const SizedBox(height: 10),
          CountStepper(
            keyPrefix: 'units',
            value: _units,
            max: 99,
            showMax: false,
            label: l10n.unitsInEach(capitalized(piecesOf(l10n, _pieceShape))),
            onChanged: (value) => setState(() {
              _units = value;
              _unitsTouched = true;
            }),
          ),
        ] else ...[
          const SizedBox(height: 4),
          _MultipackLink(
            l10n.addIsMultipack,
            onTap: enabled ? _askUnits : null,
          ),
        ],
        if (total != null) ...[const SizedBox(height: 12), _TotalBox(total)],
        const SizedBox(height: 16),
        ExpiryField(
          showErrors: _showErrors,
          onChanged: (value) => _expiry = value,
        ),
        const SizedBox(height: 16),
        SheetLabel(l10n.placeLabel),
        const SizedBox(height: 8),
        if (shown != null && places.isEmpty)
          Text(l10n.addNoPlace, style: bodyStyle())
        else ...[
          _PlaceChoice(
            places: places,
            selected: _placeId,
            onSelected: enabled ? (id) => setState(() => _placeId = id) : null,
          ),
          if (choice case CatalogChoice(
            :final match,
          ) when match.lastUsedAt != null) ...[
            const SizedBox(height: 6),
            SheetHint(l10n.addPlaceProposed),
          ],
        ],
        const SizedBox(height: 20),
        SheetPair(
          first: ComeloRaisedButton(
            label: l10n.cancel,
            onPressed: enabled ? () => Navigator.of(context).pop(false) : null,
          ),
          second: ComeloRaisedButton(
            label: l10n.addAction,
            primary: true,
            onPressed: enabled && _placeId != null ? _add : null,
          ),
        ),
      ],
    );
  }

  String _proposed(SyncState shown, List<Place> places) =>
      switch (widget.choice) {
        CatalogChoice(:final match) => proposedPlace(shown, match.productId),
        NewProductChoice() => places.first.id,
      };

  void _refresh(String _) {
    if (_showErrors) setState(() {});
  }
}

/// The name of the product, its brand and package, and its drawing.
class _Heading extends StatelessWidget {
  const _Heading({required this.choice, required this.shape});

  final AddChoice choice;

  /// The shape picked in the form, if any.
  final PackageShape? shape;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (title, brand, package, drawn) = switch (choice) {
      CatalogChoice(:final match) => (
        match.name,
        match.brand,
        match.packageDescription,
        match.shape,
      ),
      final NewProductChoice c => (
        c.byHand ? l10n.addNewProduct : c.name ?? '',
        c.byHand ? null : c.brand,
        c.packageDescription,
        c.proposedShape ?? PackageShape.generic,
      ),
    };
    final details = [?brand, ?package].join('  ·  ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SheetTitle(title),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  details,
                  style: bodyStyle(color: context.palette.inkMuted),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 10),
        ShapeDrawing(shape ?? drawn, width: 36, height: 45),
      ],
    );
  }
}

/// The underlined question that asks the pieces in each package.
class _MultipackLink extends StatelessWidget {
  const _MultipackLink(this.text, {required this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Semantics(
      button: true,
      enabled: onTap != null,
      child: GestureDetector(
        key: const ValueKey('add-multipack'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          // A comfortable touch target around a short line of text.
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              text,
              style: bodyStyle(size: 14, weight: FontWeight.w600).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: context.palette.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What the counters add, in large text on a label: "Adds 8 jars of
/// 125 g".
class _TotalBox extends StatelessWidget {
  const _TotalBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('add-total'),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: context.palette.label,
      borderRadius: BorderRadius.circular(ComeloRadii.field),
      border: Border.all(color: context.palette.labelBorder),
    ),
    child: Semantics(
      liveRegion: true,
      child: Text(text, style: bodyStyle(size: 16, weight: FontWeight.w600)),
    ),
  );
}

/// The places of the household side by side, the chosen one marked;
/// one under the other with large text.
class _PlaceChoice extends StatelessWidget {
  const _PlaceChoice({
    required this.places,
    required this.selected,
    required this.onSelected,
  });

  final List<Place> places;
  final String? selected;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 8.0;
      final perRow = largeText(context) ? 1 : 3;
      final width = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final place in places)
            SizedBox(
              width: width,
              child: PlaceTag(
                key: ValueKey('add-place-${place.id}'),
                place: place,
                selected: place.id == selected,
                textSize: 15,
                onTap: onSelected == null ? null : () => onSelected!(place.id),
              ),
            ),
        ],
      );
    },
  );
}
