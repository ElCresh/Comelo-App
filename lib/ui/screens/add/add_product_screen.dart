import 'dart:async';

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../api/product_lookup_api.dart';
import '../../../domain/pantry_item.dart';
import '../../../l10n/app_localizations.dart';
import '../../../pantry/pantry_view.dart';
import '../../../pantry/product_search.dart';
import '../../../providers.dart';
import '../../../sync/rules/barcode.dart';
import '../../../sync/rules/package_quantity.dart';
import '../../../sync/rules/state.dart';
import '../../theme/comelo_theme.dart';
import '../../widgets/item_sheet.dart';
import '../../widgets/note_pad.dart';
import '../../widgets/shape_picker.dart';
import '../../widgets/textured_surface.dart';
import '../../widgets/wood_bar.dart';
import 'add_item_form.dart';
import 'scanner_screen.dart';

/// Opens the page that adds a product to the pantry. A [scannedCode] fills
/// the search field and is looked up at once.
Future<void> showAddProduct(BuildContext context, {String? scannedCode}) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddProductScreen(scannedCode: scannedCode),
      ),
    );

/// How long the typing has to pause before a typed barcode is looked up.
const _lookupDelay = Duration(milliseconds: 600);

/// The shortest and longest text searched on Open Food Facts by name.
const _offMinLength = 3;
const _offMaxLength = 100;

final _digits = RegExp(r'^\d+$');

/// One search field: the products of the household while typing; the
/// product of a typed barcode, looked up on Open Food Facts once the typing
/// pauses; products of Open Food Facts by name only with a button; a new
/// product by hand, always. Choosing one opens the form.
class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key, this.scannedCode});

  final String? scannedCode;

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

enum _Status { searching, done, unavailable, restricted, invalid }

/// The lookup of [code] on Open Food Facts.
class _CodeLookup {
  const _CodeLookup(this.code, [this.status = _Status.searching, this.result]);

  final String code;
  final _Status status;
  final BarcodeResult? result;
}

/// The search of [text] by name on Open Food Facts.
class _NameSearch {
  const _NameSearch(
    this.text, [
    this.status = _Status.searching,
    this.results = const [],
  ]);

  final String text;
  final _Status status;
  final List<ProductProposal> results;
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  late final _text = TextEditingController(text: widget.scannedCode ?? '');
  final _scroll = ScrollController();
  Timer? _lookupTimer;
  _CodeLookup? _lookup;
  _NameSearch? _off;

  @override
  void initState() {
    super.initState();
    if (widget.scannedCode != null) _scheduleLookup(Duration.zero);
  }

  @override
  void dispose() {
    _lookupTimer?.cancel();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String get _query => _text.text.trim();

  /// The text as a barcode to look up: a valid code, not an in-store one.
  String? get _typedCode =>
      isRestrictedBarcode(_query) ? null : normalizeBarcode(_query);

  void _changed(String _) => _textChanged(_lookupDelay);

  void _textChanged(Duration lookupDelay) {
    // Results of another text go away; typed again, it is asked again.
    setState(() {
      if (_off?.text != _query) _off = null;
      if (_lookup?.code != _typedCode) _lookup = null;
    });
    _scheduleLookup(lookupDelay);
  }

  /// A code read by the scanner replaces the text and is looked up at once.
  Future<void> _scan() async {
    final code = await showScanner(context);
    if (code == null || !mounted) return;
    _text.text = code;
    _textChanged(Duration.zero);
  }

  void _scheduleLookup(Duration delay) {
    _lookupTimer?.cancel();
    if (_typedCode == null) return;
    _lookupTimer = Timer(delay, _lookUp);
  }

  Future<SyncState?> _shown() async {
    final household = await ref.read(activeHouseholdProvider.future);
    if (household == null) return null;
    return ref.read(shownStateProvider(household.id).future);
  }

  /// Looks the typed code up, unless a product of the household has it.
  Future<void> _lookUp() async {
    final code = _typedCode;
    if (code == null || _lookup?.code == code) return;
    final shown = await _shown();
    if (!mounted || shown == null || code != _typedCode) return;
    if (shown.products.any((p) => p.barcode == code)) return;
    setState(() => _lookup = _CodeLookup(code));
    _CodeLookup outcome;
    try {
      final result = await ref.read(productLookupApiProvider).barcode(code);
      outcome = _CodeLookup(code, _Status.done, result);
    } on LookupFailure catch (failure) {
      outcome = _CodeLookup(code, _failed(failure));
    }
    if (mounted && _lookup?.code == code) setState(() => _lookup = outcome);
  }

  Future<void> _searchOff() async {
    final text = _query;
    setState(() => _off = _NameSearch(text));
    _NameSearch outcome;
    try {
      final results = await ref.read(productLookupApiProvider).byName(text);
      outcome = _NameSearch(text, _Status.done, results);
    } on LookupFailure catch (failure) {
      outcome = _NameSearch(text, _failed(failure));
    }
    if (mounted && _off?.text == text) setState(() => _off = outcome);
  }

  static _Status _failed(LookupFailure failure) => switch (failure) {
    LookupUnavailable() => _Status.unavailable,
    RestrictedBarcode() => _Status.restricted,
    InvalidBarcode() => _Status.invalid,
  };

  Future<void> _choose(AddChoice choice) async {
    final added = await showAddItemForm(context, choice);
    if (added && mounted) Navigator.of(context).pop();
  }

  /// A product typed by hand: the text is its name, or its barcode when it
  /// is one.
  void _chooseNew() {
    final query = _query;
    final code = _typedCode;
    _choose(
      NewProductChoice(
        barcode: code,
        name: _digits.hasMatch(query) ? null : query,
        byHand: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final householdId = ref.watch(activeHouseholdProvider).valueOrNull?.id;
    final shown = householdId == null
        ? null
        : ref.watch(shownStateProvider(householdId)).valueOrNull;
    final catalog = shown == null
        ? const <CatalogMatch>[]
        : searchCatalog(shown, _query);

    return Scaffold(
      appBar: _BarWithBack(title: l10n.addProductTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PadHeader(
            title: null,
            search: PadSearchField(
              controller: _text,
              hint: l10n.addSearchHint,
              autofocus: widget.scannedCode == null,
              onChanged: _changed,
            ),
            trailing: ComeloRaisedButton.icon(
              key: const ValueKey('add-scan'),
              icon: Icons.qr_code_scanner,
              semanticLabel: l10n.scanAction,
              minHeight: 42,
              onPressed: _scan,
            ),
          ),
          Expanded(
            child: TexturedSurface(
              texture: 'paper',
              top: context.palette.paper,
              bottom: context.palette.paper,
              tint: 0.72,
              child: CustomPaint(
                painter: PadRulesPainter(_scroll, context.palette),
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    for (final entry in _entries(l10n, catalog))
                      _WholeLines(child: entry),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _entries(AppLocalizations l10n, List<CatalogMatch> catalog) {
    final query = _query;
    final code = _typedCode;
    final lookup = _lookup?.code == code ? _lookup : null;
    final off = _off?.text == query ? _off : null;
    final known = {for (final m in catalog) ?m.barcode};
    return [
      if (catalog.isNotEmpty) ...[
        _SectionLine(l10n.addCatalogHeader),
        for (final match in catalog)
          _ResultRow(
            key: ValueKey('catalog-${match.productId}'),
            shape: match.shape,
            name: match.name,
            details: _details(match.brand, match.packageDescription),
            onTap: () => _choose(CatalogChoice(match)),
          ),
      ],
      if (isRestrictedBarcode(query)) _Line(l10n.barcodeRestricted),
      ...?switch (lookup) {
        null => null,
        _CodeLookup(status: _Status.done, :final result?) when result.found => [
          _SectionLine(l10n.addOffSource, icon: Icons.public),
          _ResultRow(
            key: ValueKey('barcode-${result.barcode}'),
            shape: result.shape ?? PackageShape.generic,
            name: (result.name?.trim().isEmpty ?? true)
                ? result.barcode
                : result.name!,
            details: _details(result.brand, result.quantity),
            onTap: () => _choose(
              _proposed(
                barcode: result.barcode,
                name: result.name,
                brand: result.brand,
                quantity: result.quantity,
                shape: result.shape,
              ),
            ),
          ),
        ],
        _CodeLookup(:final status) => [_Line(_lookupLine(l10n, status))],
      },
      ...?switch (off) {
        null when _canSearchOff(query) => [
          _LineButton(label: l10n.addSearchOff, onPressed: _searchOff),
        ],
        null when query.isNotEmpty && !_digits.hasMatch(query) => [
          _Line(l10n.addOffTooShort),
        ],
        null => null,
        _NameSearch(status: _Status.done, :final results) => [
          if (results.every((p) => known.contains(p.barcode)))
            _Line(l10n.addOffNothing)
          else ...[
            _SectionLine(l10n.addOffSource, icon: Icons.public),
            for (final p in results)
              if (!known.contains(p.barcode))
                _ResultRow(
                  key: ValueKey('off-${p.barcode}'),
                  shape: p.shape ?? PackageShape.generic,
                  name: p.name.trim().isEmpty ? p.barcode : p.name,
                  details: _details(p.brand, p.quantity),
                  onTap: () => _choose(
                    _proposed(
                      barcode: p.barcode,
                      name: p.name,
                      brand: p.brand,
                      quantity: p.quantity,
                      shape: p.shape,
                    ),
                  ),
                ),
          ],
        ],
        _NameSearch(:final status) => [_Line(_lookupLine(l10n, status))],
      },
      _LineButton(label: l10n.addNewByHand, onPressed: _chooseNew),
    ];
  }

  static bool _canSearchOff(String query) =>
      query.length >= _offMinLength &&
      query.length <= _offMaxLength &&
      !_digits.hasMatch(query);

  static String _lookupLine(AppLocalizations l10n, _Status status) =>
      switch (status) {
        _Status.searching => l10n.addSearching,
        _Status.done => l10n.addBarcodeNotFound,
        _Status.unavailable => l10n.addOffUnavailable,
        _Status.restricted => l10n.barcodeRestricted,
        _Status.invalid => l10n.barcodeInvalid,
      };

  /// A product proposed by Open Food Facts; without a name it is completed
  /// by hand.
  static NewProductChoice _proposed({
    required String barcode,
    required String? name,
    required String? brand,
    required String? quantity,
    required PackageShape? shape,
  }) {
    final trimmed = name?.trim();
    final named = trimmed != null && trimmed.isNotEmpty;
    return NewProductChoice(
      barcode: barcode,
      name: named ? trimmed : null,
      brand: brand,
      packageDescription: quantity,
      proposedShape: shape,
      proposedUnits: packageUnits(quantity).units,
      byHand: !named,
    );
  }

  static String _details(String? brand, String? package) =>
      [?brand, ?package].join(' · ');
}

/// The title bar with a button back to the pantry.
class _BarWithBack extends StatelessWidget implements PreferredSizeWidget {
  const _BarWithBack({required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(WoodBar.height);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // An empty action on the right keeps the title centred.
      WoodBar(title: title, actions: const [SizedBox(width: 48)]),
      Positioned(
        left: 4,
        top: 0,
        bottom: 0,
        child: SafeArea(
          bottom: false,
          child: BackButton(color: ComeloColors.cream),
        ),
      ),
    ],
  );
}

/// The label of a group of results, written small on its ruled line.
class _SectionLine extends StatelessWidget {
  const _SectionLine(this.text, {this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(padMarginX + 10, 10, 12, 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (icon case final icon?) ...[
            Icon(
              icon,
              size: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.4).scale(15),
              color: context.palette.inkMuted,
            ),
            const SizedBox(width: 5),
          ],
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: bodyStyle(
                color: context.palette.inkMuted,
                size: 12.5,
                weight: FontWeight.w600,
              ).copyWith(letterSpacing: 0.3, height: 1.2),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A sentence written on the paper, such as why there are no results.
class _Line extends StatelessWidget {
  const _Line(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(padMarginX + 10, 8, 12, 5),
    child: Text(
      text,
      style: bodyStyle(
        color: context.palette.inkMuted,
        size: 14,
      ).copyWith(height: 1.2),
    ),
  );
}

/// A product to choose: its drawing in the margin, the name, and the brand
/// and package; with large text the details go under the name.
class _ResultRow extends StatelessWidget {
  const _ResultRow({
    super.key,
    required this.shape,
    required this.name,
    required this.details,
    required this.onTap,
  });

  final PackageShape shape;
  final String name;
  final String details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final nameText = Text(
      name,
      maxLines: stacked ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: bodyStyle(size: ComeloSizes.padText).copyWith(height: 1.2),
    );
    final detailsText = Text(
      details,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: stacked ? TextAlign.start : TextAlign.end,
      style: bodyStyle(
        color: context.palette.inkMuted,
        size: 13,
      ).copyWith(height: 1.2),
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              width: padMarginX,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Center(
                  child: ShapeDrawing(shape, width: 20, height: 25),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 12, 4),
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          nameText,
                          if (details.isNotEmpty) detailsText,
                        ],
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) => Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: nameText),
                            if (details.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth * 0.55,
                                ),
                                child: detailsText,
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A button written across the paper, right of the margin.
class _LineButton extends StatelessWidget {
  const _LineButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(padMarginX + 10, 9, 12, 9),
    child: ComeloRaisedButton(label: label, onPressed: onPressed),
  );
}

/// Takes the height of its child rounded up to whole ruled lines, so the
/// entries below keep sitting on the rules.
class _WholeLines extends SingleChildRenderObjectWidget {
  const _WholeLines({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWholeLines();
}

class _RenderWholeLines extends RenderShiftedBox {
  _RenderWholeLines() : super(null);

  static double _rounded(double height) =>
      (height / ComeloSizes.padLine).ceil() * ComeloSizes.padLine;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child!.getDryLayout(constraints.copyWith(minHeight: 0));
    return constraints.constrain(Size(size.width, _rounded(size.height)));
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.copyWith(minHeight: 0), parentUsesSize: true);
    size = constraints.constrain(
      Size(child.size.width, _rounded(child.size.height)),
    );
    // The text sits on the rule at the bottom of the block.
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      size.height - child.size.height,
    );
  }
}
