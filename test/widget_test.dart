import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/main.dart';

void main() {
  group('Pure conversion functions', () {
    test('Length conversions through base unit (m)', () {
      expect(convertByFactor(1, 'km', 'm', lengthUnits), closeTo(1000.0, 1e-6));
      expect(
        convertByFactor(1, 'mile', 'm', lengthUnits),
        closeTo(1609.344, 1e-6),
      );
      expect(
        convertByFactor(250, 'cm', 'm', lengthUnits),
        closeTo(2.5, 1e-6),
      );
      expect(
        convertByFactor(1609.344, 'm', 'mile', lengthUnits),
        closeTo(1.0, 1e-6),
      );
    });

    test('Weight conversions through base unit (kg)', () {
      expect(convertByFactor(1, 'kg', 'g', weightUnits), closeTo(1000.0, 1e-6));
      expect(
        convertByFactor(1, 'lb', 'kg', weightUnits),
        closeTo(0.45359237, 1e-6),
      );
      expect(
        convertByFactor(500, 'g', 'kg', weightUnits),
        closeTo(0.5, 1e-6),
      );
    });

    test('Temperature conversions between °C, °F, and K', () {
      expect(convertTemperature(0, '°C', '°F'), closeTo(32.0, 1e-6));
      expect(convertTemperature(100, '°C', '°F'), closeTo(212.0, 1e-6));
      expect(convertTemperature(212, '°F', '°C'), closeTo(100.0, 1e-6));
      expect(convertTemperature(0, '°C', 'K'), closeTo(273.15, 1e-6));
      expect(convertTemperature(273.15, 'K', '°C'), closeTo(0.0, 1e-6));
      expect(convertTemperature(32, '°F', 'K'), closeTo(273.15, 1e-6));
      expect(convertTemperature(42, '°C', '°C'), closeTo(42.0, 1e-6));
    });

    test('formatResult rounds to 4 decimals and trims trailing zeros', () {
      expect(formatResult(1000.0), '1000');
      expect(formatResult(0.45359237), '0.4536');
      expect(formatResult(12.3400), '12.34');
      expect(formatResult(-0.00001), '0');
    });
  });

  group('Navigation and ConverterPage UI', () {
    testWidgets('HomePage displays three categories and navigates back and forth', (
      tester,
    ) async {
      await tester.pumpWidget(const UnitConverterApp());

      expect(find.text('Unit Converters'), findsOneWidget);
      expect(find.text('Length'), findsOneWidget);
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('Temperature'), findsOneWidget);

      await tester.tap(find.text('Length'));
      await tester.pumpAndSettle();

      expect(find.text('Length Converter'), findsOneWidget);
      expect(find.text('1 m = 0.001 km'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Unit Converters'), findsOneWidget);
    });

    testWidgets('ConverterPage updates result, swaps units, and handles invalid input', (
      tester,
    ) async {
      await tester.pumpWidget(const UnitConverterApp());

      await tester.tap(find.text('Temperature'));
      await tester.pumpAndSettle();

      expect(find.text('Temperature Converter'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '100');
      await tester.pump();
      expect(find.text('100 °C = 212 °F'), findsOneWidget);

      await tester.tap(find.byTooltip('Swap units'));
      await tester.pump();
      expect(find.text('100 °F = 37.7778 °C'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.pump();
      expect(find.text('Please enter a valid number'), findsOneWidget);
      expect(find.text('Invalid number. Use digits only.'), findsOneWidget);
    });
  });
}
