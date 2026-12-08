import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/pantry/actions.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/expiry_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<ExpiryInput?> values;

  Future<void> start(
    WidgetTester tester, {
    ExpiryInput? initialValue,
    bool showErrors = false,
    Locale locale = const Locale('en'),
    Locale device = const Locale('en', 'GB'),
    double scale = 1,
  }) async {
    values = [];
    // The order of numeric dates follows the device, not the app language.
    tester.platformDispatcher.localeTestValue = device;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: comeloTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ExpiryField(
              initialValue: initialValue,
              showErrors: showErrors,
              onChanged: values.add,
            ),
          ),
        ),
      ),
    );
  }

  Finder textField() => find.descendant(
    of: find.byType(ExpiryField),
    matching: find.byType(TextField),
  );

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(textField(), text);
    await tester.pump();
  }

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(textField()).controller!.text;

  testWidgets('31/02 does not exist: an error on the field, no value', (
    tester,
  ) async {
    await start(tester);
    await type(tester, '31/02/2027');

    expect(find.text('There is no such date.'), findsOneWidget);
    expect(values.last, isNull);
  });

  testWidgets('a day, even a past one, is a value with no error', (
    tester,
  ) async {
    await start(tester);
    await type(tester, '3/1/2020');

    final value = values.last as ExpiryDay;
    expect(value.date, DateTime(2020, 1, 3));
    expect(find.byType(ErrorWidget), findsNothing);
    expect(find.text('There is no such date.'), findsNothing);
  });

  testWidgets('month only: 02/2027 is February 2027, valid to its end', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text('Month only'));
    await tester.pump();
    expect(find.text('Month and year'), findsOneWidget);

    await type(tester, '02/2027');

    final value = values.last as ExpiryMonth;
    expect((value.year, value.month), (2027, 2));
    expect(find.text('Valid until 28 February 2027'), findsOneWidget);
  });

  testWidgets('a month 13 does not exist', (tester) async {
    await start(tester);
    await tester.tap(find.text('Month only'));
    await tester.pump();
    await type(tester, '13/2027');

    expect(find.text('There is no such date.'), findsOneWidget);
    expect(values.last, isNull);
  });

  testWidgets('None is no expiry, and hides the field', (tester) async {
    await start(tester, initialValue: ExpiryDay(DateTime(2026, 12, 21)));
    await tester.tap(find.text('None'));
    await tester.pump();

    expect(values.last, isA<NoExpiry>());
    expect(textField(), findsNothing);
  });

  testWidgets('the field starts from the value given', (tester) async {
    await start(tester, initialValue: const ExpiryMonth(2027, 8));

    expect(fieldText(tester), '08/2027');
    await tester.tap(find.text('Day'));
    await tester.pump();
    expect(fieldText(tester), '');
    expect(values.last, isNull);

    await tester.tap(find.text('Month only'));
    await tester.pump();
    expect(fieldText(tester), '08/2027');
    expect(values.last, isA<ExpiryMonth>());
  });

  testWidgets('digits typed one at a time get the slashes of the date', (
    tester,
  ) async {
    await start(tester);
    expect(
      tester.widget<TextField>(textField()).keyboardType,
      TextInputType.number,
    );
    for (final digit in '21122027'.split('')) {
      await type(tester, fieldText(tester) + digit);
    }

    expect(find.text('21/12/2027'), findsOneWidget);
    expect((values.last as ExpiryDay).date, DateTime(2027, 12, 21));
  });

  testWidgets('text that is not a date is an error once errors are shown', (
    tester,
  ) async {
    await start(tester);
    await type(tester, '21/12');
    expect(find.text('Write the date as DD/MM/YYYY.'), findsNothing);
    expect(values.last, isNull);

    await start(tester, showErrors: true);
    expect(find.text('Write the date as DD/MM/YYYY.'), findsOneWidget);
  });

  testWidgets('the calendar of the day field fills the date picked', (
    tester,
  ) async {
    await start(tester, initialValue: ExpiryDay(DateTime(2026, 12, 21)));
    await tester.tap(find.byTooltip('Pick a date'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('24'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(fieldText(tester), '24/12/2026');
    expect((values.last as ExpiryDay).date, DateTime(2026, 12, 24));
  });

  testWidgets('the calendar opens without typing in the app order', (
    tester,
  ) async {
    await start(tester, initialValue: ExpiryDay(DateTime(2026, 12, 21)));
    await tester.tap(find.byTooltip('Pick a date'));
    await tester.pumpAndSettle();

    final dialog = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(dialog.initialEntryMode, DatePickerEntryMode.calendarOnly);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
  });

  for (final locale in const [Locale('en'), Locale('it')]) {
    testWidgets('no overflow at text 2.0 in ${locale.languageCode}', (
      tester,
    ) async {
      await start(
        tester,
        locale: locale,
        scale: 2,
        initialValue: const ExpiryMonth(2027, 8),
        showErrors: true,
      );
      expect(tester.takeException(), isNull);
      await type(tester, '31/2027');
      expect(tester.takeException(), isNull);
    });
  }

  group('the order of the device locale', () {
    testWidgets('en_US: month first, in the hint, the text and the parsing', (
      tester,
    ) async {
      await start(
        tester,
        device: const Locale('en', 'US'),
        initialValue: ExpiryDay(DateTime(2027, 12, 21)),
      );
      expect(fieldText(tester), '12/21/2027');

      await type(tester, '');
      expect(find.text('MM/DD/YYYY'), findsOneWidget);
      await type(tester, '1/5/2027');
      expect((values.last as ExpiryDay).date, DateTime(2027, 1, 5));

      await type(tester, '02/31/2027');
      expect(find.text('There is no such date.'), findsOneWidget);
      expect(values.last, isNull);

      await tester.tap(find.text('Month only'));
      await tester.pump();
      expect(find.text('MM/YYYY'), findsOneWidget);
      await type(tester, '12/2027');
      final month = values.last as ExpiryMonth;
      expect((month.year, month.month), (2027, 12));
    });

    testWidgets('en_US: the calendar fills the day month first', (
      tester,
    ) async {
      await start(
        tester,
        device: const Locale('en', 'US'),
        initialValue: ExpiryDay(DateTime(2026, 12, 21)),
      );
      await tester.tap(find.byTooltip('Pick a date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('24'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(fieldText(tester), '12/24/2026');
    });

    testWidgets('en_US: an empty field asks for the date month first', (
      tester,
    ) async {
      await start(tester, device: const Locale('en', 'US'), showErrors: true);
      expect(find.text('Write the date as MM/DD/YYYY.'), findsOneWidget);
    });

    testWidgets('it_IT: day first, in the letters of Italian', (tester) async {
      await start(
        tester,
        locale: const Locale('it'),
        device: const Locale('it', 'IT'),
        initialValue: const ExpiryMonth(2027, 12),
        showErrors: true,
      );
      expect(fieldText(tester), '12/2027');
      await type(tester, '');
      expect(find.text('Scrivi il mese come MM/AAAA.'), findsOneWidget);

      await tester.tap(find.text('Giorno'));
      await tester.pump();
      expect(find.text('Scrivi la data come GG/MM/AAAA.'), findsOneWidget);
      await type(tester, '21/12/2027');
      expect((values.last as ExpiryDay).date, DateTime(2027, 12, 21));
      await type(tester, '31/02/2027');
      expect(find.text('Questa data non esiste.'), findsOneWidget);
    });

    testWidgets('de_DE: dots, with the words of the app', (tester) async {
      await start(
        tester,
        device: const Locale('de', 'DE'),
        initialValue: ExpiryDay(DateTime(2027, 12, 21)),
      );
      expect(fieldText(tester), '21.12.2027');
      await type(tester, '');
      expect(find.text('DD.MM.YYYY'), findsOneWidget);
    });
  });
}
