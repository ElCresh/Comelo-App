import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_custom.dart';
import 'package:intl/date_symbol_data_local.dart' show dateTimeSymbolMap;
import 'package:intl/date_symbols.dart';
import 'package:intl/date_time_patterns.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// What a typed date reads as.
sealed class DateText {
  const DateText();
}

/// A date that exists.
class ValidDate extends DateText {
  const ValidDate(this.date);

  final DateTime date;
}

/// Written as a date, but no such date exists, such as 31/02/2027.
class ImpossibleDate extends DateText {
  const ImpossibleDate();
}

/// Not written as a date.
class NotADate extends DateText {
  const NotADate();
}

enum _Part { day, month, year }

/// The order of the fields of a numeric date, and what is written between
/// them, read from an intl pattern such as `d.M.y` or `M/d/y`.
class _Layout {
  _Layout(String pattern) {
    // Quoted literals are text, not fields.
    final unquoted = pattern.replaceAll(RegExp(r"'[^']*'"), '');
    String? separator;
    var end = '';
    for (final m in RegExp(r'([dMLy])\1*|[^dMLy]+').allMatches(unquoted)) {
      final token = m[0]!;
      final part = switch (token[0]) {
        'd' => _Part.day,
        'M' || 'L' => _Part.month,
        'y' => _Part.year,
        _ => null,
      };
      if (part != null) {
        parts.add(part);
        padded[part] = token.length >= 2;
        end = '';
      } else if (parts.isNotEmpty) {
        if (parts.length == 1) separator ??= token;
        end = token;
      }
    }
    this.separator = separator ?? '/';
    this.end = end;
  }

  final parts = <_Part>[];
  final padded = <_Part, bool>{};
  late final String separator;

  /// Written after the last field, such as the final dot of `y. MM. dd.`.
  late final String end;

  String format(Map<_Part, int> values) {
    String field(_Part part) {
      final value = values[part]!;
      if (part == _Part.year) return value.toString().padLeft(4, '0');
      return padded[part]! ? value.toString().padLeft(2, '0') : '$value';
    }

    return parts.map(field).join(separator) + end;
  }

  /// Reads [text] with the fields in this order; any of `/ . -` and spaces
  /// separate them. Null when it is not written as such a date.
  Map<_Part, int>? parse(String text) {
    final groups = text
        .trim()
        .replaceFirst(RegExp(r'\.$'), '')
        .split(RegExp(r'[\s/.\-]+'));
    if (groups.length != parts.length) return null;
    final values = <_Part, int>{};
    for (final (i, part) in parts.indexed) {
      final group = groups[i];
      final valid = part == _Part.year
          ? RegExp(r'^\d{4}$').hasMatch(group)
          : RegExp(r'^\d{1,2}$').hasMatch(group);
      if (!valid) return null;
      values[part] = int.parse(group);
    }
    return values;
  }
}

/// Writes the separators of [_layout] while a date is typed: after a full
/// field, such as the second digit of a day, or in place of any of
/// `/ . -` and spaces typed after a shorter one. No digit goes beyond the
/// year. Deleting, and typing anywhere but at the end, are left as typed.
class _DateFormatter extends TextInputFormatter {
  _DateFormatter(this._layout);

  final _Layout _layout;

  static final _separator = RegExp(r'[\s/.\-]');
  static final _digit = RegExp(r'\d');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final atEnd =
        newValue.selection.isCollapsed &&
        newValue.selection.baseOffset == text.length;
    if (!atEnd || _onlyDeletes(oldValue.text, text)) return newValue;

    final parts = _layout.parts;
    final out = StringBuffer();
    var index = 0;
    var group = '';
    for (final char in text.split('')) {
      if (index == parts.length) break;
      final last = index == parts.length - 1;
      if (_digit.hasMatch(char)) {
        group += char;
        out.write(char);
        if (group.length == (parts[index] == _Part.year ? 4 : 2)) {
          out.write(last ? _layout.end : _layout.separator);
          index++;
          group = '';
        }
      } else if (_separator.hasMatch(char) && group.isNotEmpty && !last) {
        out.write(_layout.separator);
        index++;
        group = '';
      }
    }
    final formatted = out.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  /// Whether [after] is [before] with some of its characters removed and
  /// none added.
  static bool _onlyDeletes(String before, String after) {
    if (after.length >= before.length) return false;
    var start = 0;
    while (start < after.length && after[start] == before[start]) {
      start++;
    }
    return before.endsWith(after.substring(start));
  }
}

final Map<String, DateSymbols> _symbols = dateTimeSymbolMap();
final Map<String, Map<String, String>> _patterns = dateTimePatternMap();

/// The intl locale with date data for [locale], made ready for
/// [DateFormat]; null when intl has none for it or its language.
String? _dateLocale(Locale locale) {
  final verified = Intl.verifiedLocale(
    locale.toString(),
    _symbols.containsKey,
    onFailure: (_) => null,
  );
  if (verified == null) return null;
  // Registered from the data of intl, whether or not Flutter has loaded the
  // locales of the app already: adding a locale keeps the others.
  if (_registered.add(verified)) {
    initializeDateFormattingCustom(
      locale: verified,
      symbols: _symbols[verified],
      patterns: _patterns[verified],
    );
  }
  return verified;
}

final _registered = <String>{};

/// The intl locale of dates written with words, such as "21 December 2027"
/// or "Dec 21": the [device] locale, region included, when it speaks the
/// language of the [app]; else the locale of the app.
String writtenDateLocale(Locale? device, Locale app) =>
    (device != null && device.languageCode == app.languageCode
        ? _dateLocale(device)
        : null) ??
    _dateLocale(app) ??
    app.toLanguageTag();

/// The intl locale of dates written with words on the device of [context].
String writtenDateLocaleOf(BuildContext context) => writtenDateLocale(
  View.maybeOf(context)?.platformDispatcher.locale,
  Localizations.localeOf(context),
);

/// Dates written with digits only, in the order of the device locale,
/// region included: 21/12/2027 in Italy and the United Kingdom, 12/21/2027
/// in the United States, 21.12.2027 in Germany. The language of the words
/// around them stays the one of the app.
class NumericDates {
  NumericDates._(String locale)
    : _day = _Layout(DateFormat.yMd(locale).pattern!),
      _month = _Layout(DateFormat.yM(locale).pattern!) {
    dayFormatter = _DateFormatter(_day);
    monthFormatter = _DateFormatter(_month);
  }

  /// The dates of the device locale, else of [app], else English.
  factory NumericDates.forLocales(Locale? device, Locale app) {
    final locale =
        (device == null ? null : _dateLocale(device)) ??
        _dateLocale(app) ??
        'en';
    return _cache.putIfAbsent(locale, () => NumericDates._(locale));
  }

  /// The dates of the device of [context].
  factory NumericDates.of(BuildContext context) => NumericDates.forLocales(
    View.maybeOf(context)?.platformDispatcher.locale,
    Localizations.localeOf(context),
  );

  static final _cache = <String, NumericDates>{};

  final _Layout _day;
  final _Layout _month;

  /// Writes the separators of a day while it is typed with digits only,
  /// for keyboards that have none.
  late final TextInputFormatter dayFormatter;

  /// Writes the separator of a month while it is typed with digits only.
  late final TextInputFormatter monthFormatter;

  String formatDay(DateTime date) => _day.format({
    _Part.day: date.day,
    _Part.month: date.month,
    _Part.year: date.year,
  });

  String formatMonth(int year, int month) =>
      _month.format({_Part.month: month, _Part.year: year});

  DateText parseDay(String text) {
    final v = _day.parse(text);
    if (v == null) return const NotADate();
    return _date(v[_Part.year]!, v[_Part.month]!, v[_Part.day]!);
  }

  /// The date is the first of the month.
  DateText parseMonth(String text) {
    final v = _month.parse(text);
    if (v == null) return const NotADate();
    return _date(v[_Part.year]!, v[_Part.month]!, 1);
  }

  /// How a day is written, in the letters of the language: DD/MM/YYYY,
  /// MM/DD/YYYY, GG.MM.AAAA...
  String dayPattern(AppLocalizations l10n) => _pattern(_day, l10n);

  String monthPattern(AppLocalizations l10n) => _pattern(_month, l10n);

  String _pattern(_Layout layout, AppLocalizations l10n) =>
      layout.parts
          .map(
            (part) => switch (part) {
              _Part.day => l10n.dateDayLetters,
              _Part.month => l10n.dateMonthLetters,
              _Part.year => l10n.dateYearLetters,
            },
          )
          .join(layout.separator) +
      layout.end;

  static DateText _date(int year, int month, int day) {
    final date = DateTime(year, month, day);
    final exists =
        year > 0 && date.year == year && date.month == month && date.day == day;
    return exists ? ValidDate(date) : const ImpossibleDate();
  }
}
