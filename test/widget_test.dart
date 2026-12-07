import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calculator/main.dart';

void main() {
  testWidgets('calculates a sum', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const ValueKey('key-9')));
    await tester.tap(find.byKey(const ValueKey('key-+')));
    await tester.tap(find.byKey(const ValueKey('key-1')));
    await tester.tap(find.byKey(const ValueKey('key-=')));
    await tester.pump();

    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('shows an error when dividing by zero', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const ValueKey('key-8')));
    await tester.tap(find.byKey(const ValueKey('key-÷')));
    await tester.tap(find.byKey(const ValueKey('key-0')));
    await tester.tap(find.byKey(const ValueKey('key-=')));
    await tester.pump();

    expect(find.text('Error'), findsOneWidget);
  });

  testWidgets('clear resets the display', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byKey(const ValueKey('key-4')));
    await tester.tap(find.byKey(const ValueKey('key-AC')));
    await tester.pump();

    final display = tester.widget<Text>(
      find.byKey(const ValueKey('calculator-display')),
    );
    expect(display.data, '0');
  });
}
