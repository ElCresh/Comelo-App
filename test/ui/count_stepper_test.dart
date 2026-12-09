import 'package:comelo/l10n/app_localizations.dart';
import 'package:comelo/ui/theme/comelo_theme.dart';
import 'package:comelo/ui/widgets/count_stepper.dart';
import 'package:comelo/ui/widgets/item_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('two steppers on one sheet have their own keys', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: comeloTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Column(
            children: [
              CountStepper(value: 2, max: 99, onChanged: (_) {}),
              CountStepper(
                keyPrefix: 'units',
                value: 99,
                max: 99,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byKey(const ValueKey('count-more')), findsOneWidget);
    expect(find.byKey(const ValueKey('units-more')), findsOneWidget);
    expect(find.byKey(const ValueKey('count-less')), findsOneWidget);
    expect(find.byKey(const ValueKey('units-less')), findsOneWidget);
    expect(find.byKey(const ValueKey('count-value')), findsOneWidget);
    expect(find.byKey(const ValueKey('units-value')), findsOneWidget);

    final unitsMore = tester.widget<ComeloRaisedButton>(
      find.byKey(const ValueKey('units-more')),
    );
    expect(unitsMore.onPressed, isNull);
    final countMore = tester.widget<ComeloRaisedButton>(
      find.byKey(const ValueKey('count-more')),
    );
    expect(countMore.onPressed, isNotNull);
  });

  testWidgets('showMax false hides "of max" and still stops at it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: comeloTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: Column(
            children: [
              CountStepper(
                keyPrefix: 'units',
                value: 99,
                max: 99,
                showMax: false,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('of 99'), findsNothing);
    expect(
      tester
          .widget<ComeloRaisedButton>(find.byKey(const ValueKey('units-more')))
          .onPressed,
      isNull,
    );
  });
}
