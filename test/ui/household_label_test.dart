import 'package:comelo/ui/widgets/household_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('the household in use is marked', (tester) async {
    await tester.pumpWidget(
      app(
        const HouseholdLabel(
          name: 'Casa mia',
          activeText: 'In uso',
          active: true,
        ),
      ),
    );
    expect(find.text('Casa mia'), findsOneWidget);
    expect(find.text('In uso'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('another household can be chosen', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      app(
        HouseholdLabel(
          name: 'Ufficio',
          activeText: 'In uso',
          tilt: -0.006,
          onTap: () => taps++,
        ),
      ),
    );
    expect(find.text('In uso'), findsNothing);
    await tester.tap(find.text('Ufficio'));
    expect(taps, 1);
  });
}
