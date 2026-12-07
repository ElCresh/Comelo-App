import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/pantry_item.dart';
import '../../l10n/app_localizations.dart';
import '../../pantry/actions.dart';
import '../../sync/rules/operation_validators.dart';
import '../../sync/rules/state.dart';
import '../theme/comelo_theme.dart';
import '../format/numeric_dates.dart';
import '../widgets/expiry_field.dart';
import '../widgets/item_sheet.dart';
import '../widgets/note_field.dart';
import '../widgets/paper_sheet.dart';
import '../widgets/pinned_note.dart';
import 'edit_product_sheet.dart';

/// Opens the form that changes the packages of [row]: their expiry and,
/// for an opened package, its opening.
Future<void> showEditItemSheet(BuildContext context, PantryItem row) =>
    showPaperSheet<void>(context, (context) => EditItemSheet(row: row));

/// The form of the packages of a row. Saving sends only what changed; a
/// link opens the form of the product.
class EditItemSheet extends ConsumerStatefulWidget {
  const EditItemSheet({super.key, required this.row});

  final PantryItem row;

  @override
  ConsumerState<EditItemSheet> createState() => _EditItemSheetState();
}

/// The expiry of [item] as the form shows it.
ExpiryInput _expiryOf(ItemRow item) {
  final date = item.expiryDate;
  if (date == null) return const NoExpiry();
  final parts = date.split('-').map(int.parse).toList();
  return item.expiryMonthOnly
      ? ExpiryMonth(parts[0], parts[1])
      : ExpiryDay(DateTime(parts[0], parts[1], parts[2]));
}

/// [expiry] as the `expiry_date` and `expiry_month_only` it is sent as.
(String?, bool) _expiryFields(ExpiryInput expiry) => switch (expiry) {
  ExpiryDay(:final date) => (_isoDate(date), false),
  ExpiryMonth(:final year, :final month) => (
    _isoDate(DateTime(year, month)),
    true,
  ),
  NoExpiry() => (null, false),
};

String _isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

class _EditItemSheetState extends ConsumerState<EditItemSheet>
    with RowSheetState<EditItemSheet> {
  /// The item the form started from; null until the shown state is read.
  ItemRow? _start;
  ExpiryInput? _expiry;
  final _openedOn = TextEditingController();
  final _openedDays = TextEditingController();
  bool _showErrors = false;
  bool _busy = false;

  @override
  PantryItem get openedRow => widget.row;

  @override
  void dispose() {
    _openedOn.dispose();
    _openedDays.dispose();
    super.dispose();
  }

  void _startFrom(ItemRow item) {
    _start = item;
    _expiry = _expiryOf(item);
    final openedOn = item.openedOn;
    if (openedOn != null) {
      _openedOn.text = NumericDates.of(
        context,
      ).formatDay(DateTime.parse(openedOn));
      _openedDays.text = item.openedShelfLifeDays?.toString() ?? '';
    }
  }

  DateText get _openedOnText =>
      NumericDates.of(context).parseDay(_openedOn.text);

  String? _openedOnError(AppLocalizations l10n) => switch (_openedOnText) {
    ImpossibleDate() => l10n.dateDoesNotExist,
    NotADate() when _showErrors => l10n.dayFormatHint(
      NumericDates.of(context).dayPattern(l10n),
    ),
    _ => null,
  };

  /// The days once opened typed; null for none. Not valid when it is not a
  /// number the contract takes.
  ({int? days, bool valid}) get _days {
    final text = _openedDays.text.trim();
    if (text.isEmpty) return (days: null, valid: true);
    final days = int.tryParse(text);
    return (
      days: days,
      valid:
          days != null &&
          isValidItemUpdateField('opened_shelf_life_days', days),
    );
  }

  Future<void> _save(PantryItem row) async {
    final start = _start;
    if (start == null || _busy) return;
    final expiry = _expiry;
    final opened = start.openedOn != null;
    final openedOn = _openedOnText;
    final days = _days;
    if (expiry == null || (opened && (openedOn is! ValidDate || !days.valid))) {
      setState(() => _showErrors = true);
      return;
    }

    final expiryChanged =
        _expiryFields(expiry) != _expiryFields(_expiryOf(start));
    String? newOpenedOn;
    Field<int?>? newDays;
    if (opened) {
      final iso = _isoDate((openedOn as ValidDate).date);
      if (iso != start.openedOn) newOpenedOn = iso;
      if (days.days != start.openedShelfLifeDays) newDays = Field(days.days);
    }
    setState(() => _busy = true);
    await act(
      (a) => a.updateItem(
        row,
        expiry: expiryChanged ? expiry : null,
        openedOn: newOpenedOn,
        openedShelfLifeDays: newDays,
      ),
    );
  }

  void _editProduct(PantryItem row) =>
      showEditProductSheet(context, row.productId);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = watchRow();
    final row = data.row;
    final item = data.item;
    if (_start == null && item != null) _startFrom(item);
    final start = _start;
    final here = data.places.where((p) => p.id == row.placeId).firstOrNull;
    final details = [
      row.name,
      ?here?.name,
      if (row.opened) l10n.openedTag,
    ].join('  ·  ');
    final enabled = !_busy;

    return PaperSheet(
      children: [
        SheetTitle(l10n.editItemTitle),
        const SizedBox(height: 4),
        Text(details, style: bodyStyle(color: ComeloColors.inkMuted)),
        if (start != null) ...[
          const SizedBox(height: 16),
          ExpiryField(
            initialValue: _expiryOf(start),
            showErrors: _showErrors,
            onChanged: (value) => _expiry = value,
          ),
          if (start.openedOn != null) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: ComeloColors.labelBorder),
            const SizedBox(height: 14),
            _OpenedTitle(l10n.openedPackage),
            const SizedBox(height: 10),
            SheetPair(
              stretch: false,
              first: NoteField(
                label: l10n.openedOnLabel,
                controller: _openedOn,
                placeholder: NumericDates.of(context).dayPattern(l10n),
                keyboardType: TextInputType.datetime,
                error: _openedOnError(l10n),
                onChanged: (_) => setState(() {}),
              ),
              second: NoteField(
                label: l10n.openedKeepsDaysLabel,
                controller: _openedDays,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                error: _showErrors && !_days.valid
                    ? l10n.openedShelfLifeTooShort
                    : null,
                onChanged: (_) => setState(() {}),
              ),
            ),
            ?_openedExpiry(context),
          ],
          const SizedBox(height: 20),
          SheetPair(
            first: ComeloRaisedButton(
              label: l10n.cancel,
              onPressed: enabled ? closeSheet : null,
            ),
            second: ComeloRaisedButton(
              label: l10n.save,
              primary: true,
              onPressed: enabled ? () => _save(row) : null,
            ),
          ),
          const SizedBox(height: 8),
          NoteLink(
            l10n.editProductLink,
            onTap: enabled ? () => _editProduct(row) : null,
          ),
        ],
      ],
    );
  }

  /// When the package expires once opened, from the day and the days typed.
  Widget? _openedExpiry(BuildContext context) {
    final openedOn = _openedOnText;
    final days = _days;
    if (openedOn is! ValidDate || !days.valid || days.days == null) {
      return null;
    }
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final opened = openedOn.date;
    final expires = DateTime(
      opened.year,
      opened.month,
      opened.day + days.days!,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: SheetHint(
        l10n.openedExpiresOn(
          DateFormat.yMMMMd(locale).format(expires),
          '${expires.day}',
        ),
      ),
    );
  }
}

/// The title of the opening part of the form, with an open padlock.
class _OpenedTitle extends StatelessWidget {
  const _OpenedTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(
        Icons.lock_open,
        size: MediaQuery.textScalerOf(
          context,
        ).clamp(maxScaleFactor: 1.4).scale(18),
        color: ComeloColors.ink,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(text, style: titleStyle(color: ComeloColors.ink, size: 17)),
      ),
    ],
  );
}
