import 'dart:math' as math;

import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/pantry_item.dart';
import '../../domain/place.dart';
import '../../domain/shelf_life.dart';
import '../../domain/urgency.dart';
import '../../l10n/app_localizations.dart';
import '../../pantry/actions.dart';
import '../../pantry/pantry_view.dart';
import '../../pantry/piece_name.dart';
import '../../sync/rules/expiry.dart';
import '../../sync/rules/package_quantity.dart';
import '../../sync/rules/state.dart';
import '../format/due_label.dart';
import '../format/numeric_dates.dart';
import '../screens/move_sheet.dart';
import '../theme/comelo_theme.dart';
import 'confirm_sheet.dart';
import 'count_stepper.dart';
import 'note_field.dart';
import 'package_item.dart' show urgencyColor;
import 'paper_sheet.dart';
import 'pinned_note.dart';
import 'sheet_state.dart';

/// Opens the editing of [row] from its sheet; [context] is the sheet's.
typedef ItemEditor = void Function(BuildContext context, PantryItem row);

/// Opens the sheet of a row of the pantry: the product and what can be
/// done with its packages. [onEdit] is called by "Edit"; without it the
/// button is disabled.
Future<void> showItemSheet(
  BuildContext context,
  PantryItem row, {
  ItemEditor? onEdit,
}) => showPaperSheet<void>(
  context,
  (context) => ItemSheet(row: row, onEdit: onEdit),
);

/// What a sheet of a row shows of the pantry.
class RowSheetData {
  const RowSheetData({
    required this.row,
    required this.places,
    required this.now,
    required this.thresholdDays,
    this.shown,
  });

  /// The row as it is now.
  final PantryItem row;
  final List<Place> places;
  final DateTime now;
  final int thresholdDays;

  /// The shown state, null while it loads.
  final SyncState? shown;

  /// The item the actions on the row act on, the oldest.
  ItemRow? get item => shown?.items.where((i) => i.id == row.id).firstOrNull;

  ProductRow? get product =>
      shown?.products.where((p) => p.id == row.productId).firstOrNull;
}

/// A sheet about one row of the pantry that follows the row as the shown
/// state changes (a sync, an action of another device) and closes when the
/// row or its household is gone.
mixin RowSheetState<T extends ConsumerStatefulWidget> on SheetState<T> {
  /// The row the sheet was opened on.
  PantryItem get openedRow;

  late PantryItem _row = openedRow;

  /// The row and what goes with it; call it in `build`.
  RowSheetData watchRow() {
    final householdId = watchHouseholdId();
    final shown = householdId == null
        ? null
        : ref.watch(shownStateProvider(householdId)).valueOrNull;
    final settings = ref.watch(settingsProvider).valueOrNull;
    var places = const <Place>[];
    if (shown != null) {
      final view = pantryView(
        shown,
        unnamed: AppLocalizations.of(context)!.unnamedProduct,
      );
      places = view.places;
      final row = followRow(view.items, _row);
      if (row == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => closeSheet());
      } else {
        _row = row;
      }
    }
    return RowSheetData(
      row: _row,
      places: places,
      now: ref.watch(accountNowProvider),
      thresholdDays: settings?.showcaseThresholdDays ?? defaultThresholdDays,
      shown: shown,
    );
  }

  /// Runs [action] with the pantry actions, then closes the sheet. A row
  /// changed meanwhile by a sync can no longer take the action: the pantry
  /// then shows what is left of it. After any other failure the sheet stays
  /// open, usable again.
  Future<void> act(
    Future<List<String>> Function(PantryActions a) action,
  ) async {
    switch (await runAction(action)) {
      case SheetActionOutcome.done || SheetActionOutcome.invalid:
        closeSheet();
      case SheetActionOutcome.failed || SheetActionOutcome.skipped:
        break;
    }
  }
}

/// The sheet of a row: the product, its expiry and the actions on its
/// packages. A counter, for a row of more packages, tells how many the
/// actions take.
class ItemSheet extends ConsumerStatefulWidget {
  const ItemSheet({super.key, required this.row, this.onEdit});

  final PantryItem row;
  final ItemEditor? onEdit;

  @override
  ConsumerState<ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends ConsumerState<ItemSheet>
    with SheetState<ItemSheet>, RowSheetState<ItemSheet> {
  int _count = 1;

  /// The count of the row when a correction was tapped, until the sheet
  /// shows the count it left: meanwhile the row is out of date, and a second
  /// correction could take more than there is.
  int? _correctingFrom;

  @override
  PantryItem get openedRow => widget.row;

  Future<void> _run(Future<List<String>> Function(PantryActions a) action) =>
      act(action);

  /// Runs a correction of the count of [row]: the sheet stays open and
  /// shows the new count, unless the row can no longer take it. The
  /// corrections wait for that new count.
  Future<void> _correct(
    PantryItem row,
    Future<List<String>> Function(PantryActions a) action,
  ) async {
    if (busy || _correctingFrom != null) return;
    setState(() => _correctingFrom = row.count);
    final outcome = await runAction(action);
    switch (outcome) {
      case SheetActionOutcome.done:
        break;
      case SheetActionOutcome.invalid:
        closeSheet();
      case SheetActionOutcome.failed || SheetActionOutcome.skipped:
        if (mounted) setState(() => _correctingFrom = null);
    }
  }

  Future<void> _useSome(RowSheetData data) async {
    final answer = await showDialog<_ShelfLife>(
      context: context,
      builder: (context) => _UseSomeDialog(
        proposed: data.product?.openedShelfLifeDays,
        pieces: data.row.countsPieces,
      ),
    );
    if (answer == null || !mounted) return;
    await _run((a) => a.open(data.row, shelfLifeDays: answer.days));
  }

  Future<void> _delete(PantryItem row, int count) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.deleteQuestion,
      body: l10n.deleteLead(row.name),
      confirmLabel: l10n.delete,
    );
    if (!confirmed || !mounted) return;
    await _run((a) => a.remove(row, count));
  }

  Future<void> _discard(PantryItem row, int count) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.discardQuestion,
      body: row.countsPieces
          ? l10n.discardLeadPieces(
              pieceAmount(l10n, row.shape, count),
              row.name,
            )
          : l10n.discardLead(count, row.name),
      confirmLabel: l10n.discardConfirm,
    );
    if (!confirmed || !mounted) return;
    await _run((a) => a.discard(row, count));
  }

  /// Asks to confirm splitting the packages of [row] into [units] pieces
  /// each; the split uses the number the person saw here, whatever the
  /// product says by then.
  Future<void> _split(PantryItem row, int units) async {
    final l10n = AppLocalizations.of(context)!;
    final pieces = piecesOf(l10n, row.shape);
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.splitQuestion(pieces),
      body: row.opened
          ? l10n.splitLeadOpened(row.name, units, pieces, units - 1)
          : l10n.splitLead(row.name, units, pieces),
      confirmLabel: l10n.splitConfirm,
    );
    if (!confirmed || !mounted) return;
    await _run((a) => a.split(row, units));
  }

  void _move(PantryItem row, int count) {
    final navigator = this.navigator;
    closeSheet();
    showMoveSheet(navigator.context, row, count: count);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = watchRow();
    final row = data.row;
    if (_correctingFrom != null && row.count != _correctingFrom) {
      _correctingFrom = null;
    }
    final correcting = _correctingFrom != null;
    final count = _count.clamp(1, row.count);
    final enabled = !busy;
    VoidCallback? when(VoidCallback action) => enabled ? action : null;
    final onEdit = widget.onEdit;
    final units = data.product?.unitsPerPackage;
    final splitUnits = !row.countsPieces && units != null && units >= 2
        ? units
        : null;
    // A correction adds or takes a whole pack: its pieces for a row of
    // pieces.
    final step = row.countsPieces ? math.max(1, units ?? 1) : 1;

    final usedUp = ComeloRaisedButton(
      label: l10n.actionUsedUp,
      primary: true,
      onPressed: when(() => _run((a) => a.consume(row, count))),
    );
    final useSome = ComeloRaisedButton(
      label: l10n.actionUseSome,
      onPressed: when(() => _useSome(data)),
    );
    final thrownAway = ComeloRaisedButton(
      label: l10n.actionThrownAway,
      onPressed: when(() => _discard(row, count)),
    );
    final move = ComeloRaisedButton(
      label: l10n.actionMove,
      onPressed: when(() => _move(row, count)),
    );
    final edit = ComeloRaisedButton(
      label: l10n.actionEdit,
      onPressed: onEdit == null ? null : when(() => onEdit(context, row)),
    );
    const gap = SizedBox(height: 10);

    return PaperSheet(
      children: [
        SheetTitle(row.name),
        const SizedBox(height: 4),
        _Details(data: data),
        if (splitUnits != null) ...[
          const SizedBox(height: 4),
          _SplitLine(
            units: splitUnits,
            shape: row.shape,
            onSplit: when(() => _split(row, splitUnits)),
          ),
        ],
        if (!row.opened) ...[
          const SizedBox(height: 4),
          _CorrectionLine(
            quantity: row.countsPieces
                ? pieceAmount(l10n, row.shape, row.count)
                : l10n.itemCount(row.count),
            onAdd: correcting
                ? null
                : when(() => _correct(row, (a) => a.addToItem(row, step))),
            onRemove: !correcting && row.count > step
                ? when(() => _correct(row, (a) => a.remove(row, step)))
                : null,
          ),
        ],
        if (row.opened && data.item != null) ...[
          const SizedBox(height: 12),
          _OpenedNote(item: data.item!, now: data.now),
        ],
        if (row.count > 1) ...[
          const SizedBox(height: 16),
          CountStepper(
            value: count,
            max: row.count,
            label: row.countsPieces
                ? capitalized(piecesOf(l10n, row.shape))
                : null,
            onChanged: (value) => setState(() => _count = value),
          ),
          const SizedBox(height: 6),
          SheetHint(l10n.countAppliesTo),
        ],
        const SizedBox(height: 18),
        usedUp,
        gap,
        // An opened package cannot be opened again.
        if (row.opened) ...[
          SheetPair(first: thrownAway, second: move),
          gap,
          edit,
        ] else ...[
          SheetPair(first: useSome, second: thrownAway),
          gap,
          SheetPair(first: move, second: edit),
        ],
        const SizedBox(height: 8),
        NoteLink(
          l10n.actionDelete,
          onTap: enabled ? () => _delete(row, count) : null,
        ),
      ],
    );
  }
}

/// The expiry of the row (how soon, in its colour, then the date) and its
/// quantity.
class _Details extends StatelessWidget {
  const _Details({required this.data});

  final RowSheetData data;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = writtenDateLocaleOf(context);
    final row = data.row;
    final expiry = row.expiry;
    final urgency = urgencyOf(
      expiry,
      now: data.now,
      thresholdDays: data.thresholdDays,
    );
    final soon = switch (urgency) {
      Urgency.expired ||
      Urgency.today ||
      Urgency.tomorrow ||
      Urgency.soon => true,
      _ => false,
    };
    final date = expiry == null
        ? l10n.noDate
        : (expiry.monthOnly
                  ? DateFormat.yMMMM(locale)
                  : DateFormat.yMMMMd(locale))
              .format(expiry.effectiveDate);
    final rest = [date, ?(row.quantity ?? countLabel(context, row))];
    return Text.rich(
      TextSpan(
        children: [
          if (soon) ...[
            TextSpan(
              text: dueLabel(
                l10n,
                locale,
                expiry,
                now: data.now,
                thresholdDays: data.thresholdDays,
              ),
              style: bodyStyle(
                color: urgencyColor(context.palette, urgency),
                weight: FontWeight.w600,
              ),
            ),
            const TextSpan(text: '  ·  '),
          ],
          TextSpan(text: rest.join('  ·  ')),
        ],
      ),
      style: bodyStyle(color: context.palette.inkMuted),
    );
  }
}

/// What a packs row of a multipack counts, with the link that splits it into
/// pieces.
class _SplitLine extends StatelessWidget {
  const _SplitLine({
    required this.units,
    required this.shape,
    required this.onSplit,
  });

  final int units;
  final PackageShape shape;
  final VoidCallback? onSplit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = bodyStyle(color: context.palette.inkMuted);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.countsPacksOf(units, pieceNoun(l10n, shape, units)),
          style: style,
        ),
        Text('  ·  ', style: style),
        Semantics(
          link: true,
          child: GestureDetector(
            key: const ValueKey('item-split'),
            behavior: HitTestBehavior.opaque,
            onTap: onSplit,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  l10n.splitInto(piecesOf(l10n, shape)),
                  style: bodyStyle(weight: FontWeight.w600).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: context.palette.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// How much of the row is in the pantry, with the buttons that add or take
/// one pack, to correct a count entered wrong.
class _CorrectionLine extends StatelessWidget {
  const _CorrectionLine({
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  /// The count with its noun, as the pantry lists it ("16 jars").
  final String quantity;
  final VoidCallback? onAdd;

  /// Null when the row has no more than one pack.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Text(
      l10n.inPantry(quantity),
      style: bodyStyle(color: context.palette.inkMuted),
    );
    final remove = SizedBox(
      width: 52,
      child: Tooltip(
        message: l10n.removeOnePack,
        excludeFromSemantics: true,
        child: ComeloRaisedButton(
          key: const ValueKey('item-remove-pack'),
          label: '−',
          semanticLabel: l10n.removeOnePack,
          onPressed: onRemove,
          minHeight: 48,
        ),
      ),
    );
    final add = SizedBox(
      width: 52,
      child: Tooltip(
        message: l10n.addOnePack,
        excludeFromSemantics: true,
        child: ComeloRaisedButton(
          key: const ValueKey('item-add-pack'),
          label: '+',
          semanticLabel: l10n.addOnePack,
          onPressed: onAdd,
          minHeight: 48,
        ),
      ),
    );
    if (largeText(context)) {
      // Large text: the buttons under the quantity.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text,
          const SizedBox(height: 8),
          Row(children: [remove, const SizedBox(width: 8), add]),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: text),
        remove,
        const SizedBox(width: 8),
        add,
      ],
    );
  }
}

/// A label stuck on the sheet of an opened package: when it was opened and
/// how long it keeps.
class _OpenedNote extends StatelessWidget {
  const _OpenedNote({required this.item, required this.now});

  final ItemRow item;
  final DateTime now;

  static DateTime _date(String date) {
    final parts = date.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = writtenDateLocaleOf(context);
    String format(DateTime d) =>
        (d.year == now.year
                ? DateFormat.MMMMd(locale)
                : DateFormat.yMMMMd(locale))
            .format(d);

    final opened = _date(item.openedOn!);
    final days = item.openedShelfLifeDays;
    String? keeps;
    if (days != null) {
      final until = DateTime(
        opened.year,
        opened.month,
        opened.day + clampShelfLifeDays(days),
      );
      // The package expires on the earlier of the two dates, as the rules
      // compute it.
      final expires = _date(
        effectiveExpiry(
          expiryDate: item.expiryDate,
          expiryMonthOnly: item.expiryMonthOnly,
          openedOn: item.openedOn,
          openedShelfLifeDays: days,
        )!,
      );
      final printedOn = item.expiryDate;
      final printed = printedOn == null
          ? null
          : ExpiryDate(
              _date(printedOn),
              monthOnly: item.expiryMonthOnly,
            ).effectiveDate;
      // The printed date is worth telling only when the opening brings
      // the expiry forward.
      keeps = printed != null && printed.isAfter(until)
          ? l10n.openedKeepsPrinted(
              days,
              format(expires),
              '${expires.day}',
              format(printed),
              '${printed.day}',
            )
          : l10n.openedKeeps(days, format(expires), '${expires.day}');
    }

    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: palette.label,
        borderRadius: BorderRadius.circular(ComeloRadii.label),
        border: Border.all(color: palette.labelBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(1, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1, right: 8),
            child: Icon(Icons.lock_open, size: 18, color: palette.ink),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.openedOnDay(format(opened), '${opened.day}'),
                  style: bodyStyle(weight: FontWeight.w600),
                ),
                if (keeps != null)
                  Text(
                    keeps,
                    style: bodyStyle(
                      color: palette.inkMuted,
                      size: 14,
                    ).copyWith(height: 1.35),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The days a package keeps once opened; null when not known.
typedef _ShelfLife = ({int? days});

/// Asks how long the package keeps once opened, proposing [proposed].
class _UseSomeDialog extends StatefulWidget {
  const _UseSomeDialog({required this.proposed, required this.pieces});

  final int? proposed;

  /// Whether the row counts pieces: the text then says "product".
  final bool pieces;

  @override
  State<_UseSomeDialog> createState() => _UseSomeDialogState();
}

class _UseSomeDialogState extends State<_UseSomeDialog> {
  late final _days = TextEditingController(
    text: widget.proposed?.toString() ?? '',
  );
  String? _error;

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  void _submit() {
    final days = parseShelfLifeDays(_days.text);
    if (!days.valid) {
      setState(
        () => _error = AppLocalizations.of(
          context,
        )!.shelfLifeDaysRange(maxShelfLifeDays),
      );
      return;
    }
    Navigator.of(context).pop<_ShelfLife>((days: days.days));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.actionUseSome),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.pieces ? l10n.useSomeLeadPieces : l10n.useSomeLead),
          const SizedBox(height: 12),
          NoteField(
            label: l10n.openedShelfLifeLabel,
            controller: _days,
            error: _error,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.openIt)),
      ],
    );
  }
}

/// A button standing out from the paper, lit from the top; pressing it
/// pushes it into the surface.
class ComeloRaisedButton extends StatefulWidget {
  const ComeloRaisedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.danger = false,
    this.trailingIcon,
    this.semanticLabel,
    this.minHeight = 46,
  }) : icon = null;

  /// A square button with [icon]; [semanticLabel] says what it does.
  const ComeloRaisedButton.icon({
    super.key,
    required IconData this.icon,
    required String this.semanticLabel,
    required this.onPressed,
    this.minHeight = 46,
  }) : label = '',
       primary = false,
       danger = false,
       trailingIcon = null;

  final String label;

  /// Drawn instead of [label].
  final IconData? icon;

  /// Null disables the button, for example while a request is in flight.
  final VoidCallback? onPressed;

  /// Primary buttons are made of dark wood with cream lettering, the others
  /// of card.
  final bool primary;

  /// Danger buttons are red with cream lettering.
  final bool danger;

  /// Drawn after [label], such as the sign of a page that opens outside.
  final IconData? trailingIcon;

  /// What a screen reader says instead of [label], for a symbol.
  final String? semanticLabel;

  /// The height of the button with a single line of text at normal size.
  final double minHeight;

  @override
  State<ComeloRaisedButton> createState() => _ComeloRaisedButtonState();
}

class _ComeloRaisedButtonState extends State<ComeloRaisedButton> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(ComeloRadii.button);
    final palette = context.palette;
    final primary = widget.primary;
    final danger = widget.danger;
    // Dark wood takes the evening veil; the card does not change.
    final top = danger
        ? dangerButtonTop(palette)
        : primary
        ? Color.alphaBlend(palette.woodVeil, ComeloColors.woodDarkTop)
        : ComeloColors.sheetButtonTop;
    final bottom = danger
        ? dangerButtonBottom(palette)
        : primary
        ? Color.alphaBlend(palette.woodVeil, ComeloColors.woodDarkBottom)
        : ComeloColors.sheetButtonBottom;
    final lettering = primary || danger ? ComeloColors.cream : palette.ink;
    final colors = _pressed
        ? [Color.lerp(bottom, Colors.black, 0.12)!, top]
        : [Color.lerp(top, Colors.white, 0.35)!, top, bottom];
    final stops = _pressed ? [0.0, 1.0] : [0.0, 0.06, 1.0];
    final enabled = widget.onPressed != null;
    final semanticLabel = widget.semanticLabel;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: widget.onPressed,
        child: Opacity(
          opacity: enabled ? 1 : 0.6,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            constraints: BoxConstraints(
              minHeight: widget.minHeight,
              // An icon button is square.
              minWidth: widget.icon == null ? 0 : widget.minHeight,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: danger
                    ? dangerButtonBorder(palette)
                    : primary
                    ? const Color(0xFF2A190B)
                    : ComeloColors.sheetButtonBorder,
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors,
                stops: stops,
              ),
              boxShadow: _pressed
                  ? const []
                  : [ComeloShadows.raised.toBoxShadow()],
            ),
            child: switch (widget.icon) {
              final icon? => Icon(icon, size: 22, color: palette.ink),
              null => _withTrailingIcon(
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  style:
                      bodyStyle(
                        color: lettering,
                        size: ComeloSizes.body,
                        weight: FontWeight.w600,
                      ).copyWith(
                        shadows: primary || danger
                            ? engravedOnDark
                            : engravedOnLight,
                      ),
                ),
                widget.trailingIcon,
                lettering,
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// [text] followed by [icon], if any.
Widget _withTrailingIcon(Widget text, IconData? icon, Color color) {
  if (icon == null) return text;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: text),
      const SizedBox(width: 6),
      Icon(icon, size: 18, color: color),
    ],
  );
}

/// The red of a danger button: the urgent ink of [palette], darkened so
/// that cream lettering on it is AA.
Color dangerButtonTop(ComeloPalette palette) =>
    Color.lerp(palette.urgent, Colors.black, 0.15)!;
Color dangerButtonBottom(ComeloPalette palette) =>
    Color.lerp(palette.urgent, Colors.black, 0.35)!;
Color dangerButtonBorder(ComeloPalette palette) =>
    Color.lerp(palette.urgent, Colors.black, 0.55)!;

/// The packages (or pieces) in the row of [item], or null for a single one.
/// A row of pieces says the quantity of a piece too ("8 jars of 125 g")
/// unless [withQuantity] is false ("8 jars").
String? countLabel(
  BuildContext context,
  PantryItem item, {
  bool withQuantity = true,
}) {
  final l10n = AppLocalizations.of(context)!;
  if (item.countsPieces) {
    if (!withQuantity) return pieceAmount(l10n, item.shape, item.count);
    return pieceAmountOf(
      l10n,
      item.shape,
      item.count,
      packageUnits(item.packageDescription).unitQuantity,
    );
  }
  return item.count > 1 ? l10n.itemCount(item.count) : null;
}
