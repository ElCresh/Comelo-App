import 'package:comelo_design/comelo_design.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../pantry/actions.dart';
import '../format/numeric_dates.dart';
import '../theme/comelo_theme.dart';
import 'note_field.dart';
import 'paper_sheet.dart';

enum _Mode { day, month, none }

/// The expiry of a package: a day, a month only (the package prints no
/// day) or none. The day and the month are typed; the day can also be
/// picked from a calendar.
///
/// [onChanged] gets the expiry at every change, or null while the text
/// typed is not a date. A date that does not exist is an error on the field
/// at once; text not yet a date is an error only with [showErrors], which
/// the form sets once it is submitted.
class ExpiryField extends StatefulWidget {
  const ExpiryField({
    super.key,
    this.initialValue,
    required this.onChanged,
    this.showErrors = false,
  });

  /// The expiry the field starts from; null starts from an empty day.
  final ExpiryInput? initialValue;
  final ValueChanged<ExpiryInput?> onChanged;
  final bool showErrors;

  @override
  State<ExpiryField> createState() => _ExpiryFieldState();
}

class _ExpiryFieldState extends State<ExpiryField> {
  late _Mode _mode;
  final _day = TextEditingController();
  final _month = TextEditingController();

  late NumericDates _dates;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dates = NumericDates.of(context);
    if (_started) return;
    _started = true;
    switch (widget.initialValue) {
      case null:
        _mode = _Mode.day;
      case ExpiryDay(:final date):
        _mode = _Mode.day;
        _day.text = _dates.formatDay(date);
      case ExpiryMonth(:final year, :final month):
        _mode = _Mode.month;
        _month.text = _dates.formatMonth(year, month);
      case NoExpiry():
        _mode = _Mode.none;
    }
  }

  @override
  void dispose() {
    _day.dispose();
    _month.dispose();
    super.dispose();
  }

  DateText? get _text => switch (_mode) {
    _Mode.day => _dates.parseDay(_day.text),
    _Mode.month => _dates.parseMonth(_month.text),
    _Mode.none => null,
  };

  ExpiryInput? get _value => switch ((_mode, _text)) {
    (_Mode.none, _) => const NoExpiry(),
    (_Mode.day, ValidDate(:final date)) => ExpiryDay(date),
    (_Mode.month, ValidDate(:final date)) => ExpiryMonth(date.year, date.month),
    _ => null,
  };

  void _changed() {
    setState(() {});
    widget.onChanged(_value);
  }

  void _select(_Mode mode) {
    if (mode == _mode) return;
    _mode = mode;
    _changed();
  }

  Future<void> _pickDay() async {
    final first = DateTime(2000);
    final last = DateTime(2100, 12, 31);
    var initial = switch (_dates.parseDay(_day.text)) {
      ValidDate(:final date) => date,
      _ => DateUtils.dateOnly(DateTime.now()),
    };
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
      // Typing in the picker would follow the app language, not the order
      // of the device; days are typed in the field instead.
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null || !mounted) return;
    _day.text = _dates.formatDay(picked);
    _changed();
  }

  String? _error(AppLocalizations l10n) => switch (_text) {
    ImpossibleDate() => l10n.dateDoesNotExist,
    NotADate() when widget.showErrors =>
      _mode == _Mode.month
          ? l10n.monthFormatHint(_dates.monthPattern(l10n))
          : l10n.dayFormatHint(_dates.dayPattern(l10n)),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = writtenDateLocaleOf(context);
    final value = _value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetLabel(l10n.expiryLabel),
        const SizedBox(height: 6),
        _Segmented(
          labels: {
            _Mode.day: l10n.expiryModeDay,
            _Mode.month: l10n.expiryModeMonth,
            _Mode.none: l10n.expiryModeNone,
          },
          selected: _mode,
          onSelected: _select,
        ),
        if (_mode == _Mode.day) ...[
          const SizedBox(height: 12),
          NoteField(
            key: const ValueKey('expiry-day'),
            label: l10n.expiryModeDay,
            controller: _day,
            placeholder: _dates.dayPattern(l10n),
            keyboardType: TextInputType.number,
            inputFormatters: [_dates.dayFormatter],
            error: _error(l10n),
            onChanged: (_) => _changed(),
            suffix: IconButton(
              tooltip: l10n.pickDate,
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.calendar_today_outlined,
                size: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.4).scale(20),
              ),
              color: context.palette.ink,
              onPressed: _pickDay,
            ),
          ),
        ],
        if (_mode == _Mode.month) ...[
          const SizedBox(height: 12),
          NoteField(
            key: const ValueKey('expiry-month'),
            label: l10n.expiryMonthLabel,
            controller: _month,
            placeholder: _dates.monthPattern(l10n),
            keyboardType: TextInputType.number,
            inputFormatters: [_dates.monthFormatter],
            error: _error(l10n),
            onChanged: (_) => _changed(),
          ),
          if (value case ExpiryMonth(:final year, :final month)) ...[
            const SizedBox(height: 6),
            SheetHint(
              l10n.expiryValidUntil(
                DateFormat.yMMMMd(locale).format(DateTime(year, month + 1, 0)),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// A choice among a few options, carved into the paper with the chosen one
/// raised; stacked when large text would squeeze them.
class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> labels;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(ComeloRadii.field);
    final segments = [
      for (final MapEntry(key: option, value: label) in labels.entries)
        _Segment(
          label: label,
          selected: option == selected,
          onTap: () => onSelected(option),
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.label,
        borderRadius: radius,
        border: Border.all(color: context.palette.ink.withValues(alpha: 0.45)),
        boxShadow: const [
          BoxShadow(
            color: ComeloColors.padButtonHighlight,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: largeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: segments,
              )
            : Row(
                children: [
                  for (final segment in segments) Expanded(child: segment),
                ],
              ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const top = ComeloColors.sheetButtonTop;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: selected
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: ComeloColors.sheetButtonBorder),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(top, Colors.white, 0.35)!,
                      top,
                      ComeloColors.sheetButtonBottom,
                    ],
                    stops: const [0, 0.06, 1],
                  ),
                  boxShadow: [ComeloShadows.raised.toBoxShadow()],
                )
              : null,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: selected
                ? bodyStyle(
                    size: 14,
                    weight: FontWeight.w600,
                  ).copyWith(shadows: engravedOnLight)
                : bodyStyle(color: context.palette.inkMuted, size: 14),
          ),
        ),
      ),
    );
  }
}
