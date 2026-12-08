import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/ui/format/numeric_dates.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final it = lookupAppLocalizations(const Locale('it'));

  NumericDates dates(Locale? device, {Locale app = const Locale('en')}) =>
      NumericDates.forLocales(device, app);

  DateTime? day(NumericDates d, String text) => switch (d.parseDay(text)) {
    ValidDate(:final date) => date,
    _ => null,
  };

  DateTime? month(NumericDates d, String text) => switch (d.parseMonth(text)) {
    ValidDate(:final date) => date,
    _ => null,
  };

  test('it_IT: day, month, padded, in the letters of Italian', () {
    final d = dates(const Locale('it', 'IT'), app: const Locale('it'));
    expect(d.formatDay(DateTime(2027, 12, 21)), '21/12/2027');
    expect(d.formatDay(DateTime(2027, 1, 5)), '05/01/2027');
    expect(d.formatMonth(2027, 2), '02/2027');
    expect(day(d, '21/12/2027'), DateTime(2027, 12, 21));
    expect(day(d, '5.1.2027'), DateTime(2027, 1, 5));
    expect(month(d, '2/2027'), DateTime(2027, 2));
    expect(d.dayPattern(it), 'GG/MM/AAAA');
    expect(d.monthPattern(it), 'MM/AAAA');
  });

  test('en_GB: day first', () {
    final d = dates(const Locale('en', 'GB'));
    expect(d.formatDay(DateTime(2027, 12, 21)), '21/12/2027');
    expect(d.formatMonth(2027, 12), '12/2027');
    expect(day(d, '21/12/2027'), DateTime(2027, 12, 21));
    expect(month(d, '12/2027'), DateTime(2027, 12));
    expect(d.dayPattern(en), 'DD/MM/YYYY');
    expect(d.monthPattern(en), 'MM/YYYY');
  });

  test('en_US: month first, not padded', () {
    final d = dates(const Locale('en', 'US'));
    expect(d.formatDay(DateTime(2027, 12, 21)), '12/21/2027');
    expect(d.formatDay(DateTime(2027, 1, 5)), '1/5/2027');
    expect(d.formatMonth(2027, 12), '12/2027');
    expect(day(d, '12/21/2027'), DateTime(2027, 12, 21));
    expect(month(d, '2/2027'), DateTime(2027, 2));
    expect(d.dayPattern(en), 'MM/DD/YYYY');
    expect(d.monthPattern(en), 'MM/YYYY');
  });

  test('en_US: 02/31 does not exist, and 21/12 is no month 21', () {
    final d = dates(const Locale('en', 'US'));
    expect(d.parseDay('02/31/2027'), isA<ImpossibleDate>());
    expect(d.parseDay('21/12/2027'), isA<ImpossibleDate>());
    expect(d.parseMonth('13/2027'), isA<ImpossibleDate>());
  });

  test('de_DE: dots, with the words of the app', () {
    final d = dates(const Locale('de', 'DE'));
    expect(d.formatDay(DateTime(2027, 12, 21)), '21.12.2027');
    expect(day(d, '21.12.2027'), DateTime(2027, 12, 21));
    expect(d.dayPattern(en), 'DD.MM.YYYY');
    expect(d.dayPattern(it), 'GG.MM.AAAA');
  });

  test('a device locale with no date data falls back to the app', () {
    final d = dates(const Locale('xx', 'YY'), app: const Locale('it'));
    expect(d.formatDay(DateTime(2027, 12, 21)), '21/12/2027');
    expect(dates(null, app: const Locale('it')), same(d));
  });

  test('text not written as a date', () {
    final d = dates(const Locale('en', 'GB'));
    for (final text in ['', '21/12', '21/12/27', 'a/b/2027', '1/2/3/2027']) {
      expect(d.parseDay(text), isA<NotADate>(), reason: text);
    }
    expect(d.parseMonth('2027'), isA<NotADate>());
  });

  group('written dates', () {
    final date = DateTime(2027, 12, 21);
    String written(Locale? device, Locale app) =>
        DateFormat.yMMMMd(writtenDateLocale(device, app)).format(date);
    String short(Locale? device, Locale app) =>
        DateFormat.MMMd(writtenDateLocale(device, app)).format(date);

    test('follow the device region when its language is the app one', () {
      const en = Locale('en');
      expect(written(const Locale('en', 'GB'), en), '21 December 2027');
      expect(short(const Locale('en', 'GB'), en), '21 Dec');
      expect(written(const Locale('en', 'US'), en), 'December 21, 2027');
      expect(short(const Locale('en', 'US'), en), 'Dec 21');
    });

    test('it_IT stays Italian', () {
      expect(
        written(const Locale('it', 'IT'), const Locale('it')),
        '21 dicembre 2027',
      );
    });

    test('use the app language when the device speaks another', () {
      expect(
        written(const Locale('it', 'IT'), const Locale('en')),
        'December 21, 2027',
      );
      expect(
        written(const Locale('en', 'GB'), const Locale('it')),
        '21 dicembre 2027',
      );
      expect(written(null, const Locale('en')), 'December 21, 2027');
    });
  });

  group('the formatters of the fields', () {
    final itIT = dates(const Locale('it', 'IT'), app: const Locale('it'));

    TextEditingValue at(String text) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );

    /// The text after typing [keys] one at a time into an empty field.
    List<String> typing(TextInputFormatter formatter, String keys) {
      var value = TextEditingValue.empty;
      final texts = <String>[];
      for (final key in keys.split('')) {
        value = formatter.formatEditUpdate(value, at(value.text + key));
        texts.add(value.text);
      }
      return texts;
    }

    String typed(TextInputFormatter formatter, String keys) =>
        typing(formatter, keys).last;

    TextEditingValue backspace(TextInputFormatter formatter, String text) {
      final shorter = text.substring(0, text.length - 1);
      return formatter.formatEditUpdate(at(text), at(shorter));
    }

    TextEditingValue paste(TextInputFormatter formatter, String text) =>
        formatter.formatEditUpdate(TextEditingValue.empty, at(text));

    test('it_IT day: the slash comes as the digits are typed', () {
      expect(typing(itIT.dayFormatter, '21122027'), [
        '2',
        '21/',
        '21/1',
        '21/12/',
        '21/12/2',
        '21/12/20',
        '21/12/202',
        '21/12/2027',
      ]);
    });

    test('it_IT day: no digit after the year', () {
      expect(typed(itIT.dayFormatter, '211220279'), '21/12/2027');
    });

    test('it_IT month: the slash comes after the month', () {
      expect(typed(itIT.monthFormatter, '12'), '12/');
      expect(typed(itIT.monthFormatter, '122027'), '12/2027');
      expect(typed(itIT.monthFormatter, '1220279'), '12/2027');
    });

    test('backspace removes the slash and does not add it back', () {
      final f = itIT.dayFormatter;
      var text = '21/12/';
      final texts = <String>[];
      while (text.isNotEmpty) {
        text = backspace(f, text).text;
        texts.add(text);
      }
      expect(texts, ['21/12', '21/1', '21/', '21', '2', '']);
    });

    test('a digit typed after a backspace goes on with the date', () {
      final f = itIT.dayFormatter;
      final back = backspace(f, '21/12/');
      final value = f.formatEditUpdate(back, at('${back.text}2'));
      expect(value.text, '21/12/2');
    });

    test('de_DE: dots', () {
      expect(
        typed(dates(const Locale('de', 'DE')).dayFormatter, '21122027'),
        '21.12.2027',
      );
    });

    test('en_US: month first', () {
      expect(
        typed(dates(const Locale('en', 'US')).dayFormatter, '12212027'),
        '12/21/2027',
      );
    });

    test('ko_KR: year first, with its separator and final dot', () {
      final ko = dates(const Locale('ko', 'KR'));
      expect(ko.formatDay(DateTime(2027, 12, 21)), '2027. 12. 21.');
      expect(typed(ko.dayFormatter, '2027'), '2027. ');
      expect(typed(ko.dayFormatter, '20271221'), '2027. 12. 21.');
      expect(
        day(ko, typed(ko.dayFormatter, '20271221')),
        DateTime(2027, 12, 21),
      );
    });

    test('a pasted date takes the separator of the locale', () {
      expect(paste(itIT.dayFormatter, '21/12/2027').text, '21/12/2027');
      expect(paste(itIT.dayFormatter, '21-12-2027').text, '21/12/2027');
      expect(paste(itIT.dayFormatter, '21122027').text, '21/12/2027');
    });

    test('a separator typed by hand is kept', () {
      final f = itIT.dayFormatter;
      expect(typed(f, '1/'), '1/');
      expect(typed(f, '1/5/2027'), '1/5/2027');
      expect(day(itIT, typed(f, '1/5/2027')), DateTime(2027, 5, 1));
      expect(typed(f, '1-5-2027'), '1/5/2027');
      // A second separator, as after one added for the user, is dropped.
      expect(typed(f, '21/'), '21/');
    });

    test('the cursor stays at the end after a separator is added', () {
      final value = itIT.dayFormatter.formatEditUpdate(at('2'), at('21'));
      expect(value.text, '21/');
      expect(value.selection, const TextSelection.collapsed(offset: 3));
    });
  });
}
