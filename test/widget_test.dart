import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/main.dart';

void main() {
  test('Conversion functions work accurately', () {
    expect(convert(1, 'km', 'm', lengthUnits), closeTo(1000, 1e-6));
    expect(convert(1, 'mile', 'm', lengthUnits), closeTo(1609.344, 1e-6));
    expect(convert(1, 'kg', 'g', weightUnits), closeTo(1000, 1e-6));
    expect(convert(1, 'lb', 'kg', weightUnits), closeTo(0.45359237, 1e-6));
    expect(convertTemp(100, '°C', '°F'), closeTo(212, 1e-6));
    expect(convertTemp(0, '°C', 'K'), closeTo(273.15, 1e-6));
  });

  testWidgets('Navigation, conversion, swap, and invalid input', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    expect(find.text('Length'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Temperature'), findsOneWidget);

    await tester.tap(find.text('Temperature'));
    await tester.pumpAndSettle();

    expect(find.text('Temperature Converter'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();
    expect(find.text('100.0000 °C = 212.0000 °F'), findsOneWidget);

    await tester.tap(find.byTooltip('Swap units'));
    await tester.pump();
    expect(find.text('100.0000 °F = 37.7778 °C'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.text('Please enter a valid number'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Converters'), findsOneWidget);
  });
}
