import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Calculator should display 0 initially', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    expect(find.byKey(const Key('display')), findsOneWidget);
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('Calculator should handle digit input', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('1'));
    await tester.pump();

    final display = tester.widget<Text>(find.byKey(const Key('display')));
    expect(display.data, '1');
  });

  testWidgets('Calculator should handle simple addition', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('2'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('='));
    await tester.pump();

    final display = tester.widget<Text>(find.byKey(const Key('display')));
    expect(display.data, '5');
  });

  testWidgets('Calculator should handle AC clear', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.text('5'));
    await tester.tap(find.text('AC'));
    await tester.pump();

    final display = tester.widget<Text>(find.byKey(const Key('display')));
    expect(display.data, '0');
  });
}
