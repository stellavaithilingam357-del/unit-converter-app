import 'package:flutter_test/flutter_test.dart';

import 'package:unit_converter_app/models/conversion_category.dart';
import 'package:unit_converter_app/services/conversion_service.dart';

void main() {
  group('Length conversions', () {
    test('converts meters to kilometers, centimeters, and millimeters', () {
      expect(
        ConversionService.convertLength(1500, 'Meter', 'Kilometer'),
        closeTo(1.5, 1e-9),
      );
      expect(
        ConversionService.convertLength(2.5, 'Meter', 'Centimeter'),
        closeTo(250.0, 1e-9),
      );
      expect(
        ConversionService.convertLength(1.25, 'Meter', 'Millimeter'),
        closeTo(1250.0, 1e-9),
      );
    });

    test('converts between metric and imperial units accurately', () {
      expect(
        ConversionService.convertLength(1, 'Mile', 'Kilometer'),
        closeTo(1.609344, 1e-9),
      );
      expect(
        ConversionService.convertLength(1, 'Foot', 'Inch'),
        closeTo(12.0, 1e-9),
      );
      expect(
        ConversionService.convertLength(1, 'Inch', 'Centimeter'),
        closeTo(2.54, 1e-9),
      );
      expect(
        ConversionService.convertLength(1, 'Kilometer', 'Mile'),
        closeTo(0.621371192237, 1e-9),
      );
    });

    test('handles zero and decimal length values', () {
      expect(
        ConversionService.convertLength(0, 'Kilometer', 'Meter'),
        equals(0.0),
      );
      expect(
        ConversionService.convertLength(0.75, 'Foot', 'Centimeter'),
        closeTo(22.86, 1e-9),
      );
    });

    test('rejects negative length values', () {
      expect(
        () => ConversionService.convertLength(-5, 'Meter', 'Centimeter'),
        throwsA(isA<ConversionException>()),
      );
    });
  });

  group('Weight conversions', () {
    test('converts kilograms to grams, milligrams, pounds, and ounces', () {
      expect(
        ConversionService.convertWeight(2, 'Kilogram', 'Gram'),
        closeTo(2000.0, 1e-9),
      );
      expect(
        ConversionService.convertWeight(1, 'Gram', 'Milligram'),
        closeTo(1000.0, 1e-9),
      );
      expect(
        ConversionService.convertWeight(1, 'Kilogram', 'Pound'),
        closeTo(2.20462262185, 1e-8),
      );
      expect(
        ConversionService.convertWeight(1, 'Pound', 'Ounce'),
        closeTo(16.0, 1e-9),
      );
    });

    test('handles decimal weight inputs accurately', () {
      expect(
        ConversionService.convertWeight(2.5, 'Pound', 'Kilogram'),
        closeTo(1.133980925, 1e-8),
      );
      expect(
        ConversionService.convertWeight(0.5, 'Ounce', 'Gram'),
        closeTo(14.1747615625, 1e-8),
      );
    });

    test('rejects negative weight values', () {
      expect(
        () => ConversionService.convertWeight(-1.2, 'Kilogram', 'Gram'),
        throwsA(isA<ConversionException>()),
      );
    });
  });

  group('Temperature conversions', () {
    test('converts standard freezing and boiling points accurately', () {
      expect(
        ConversionService.convertTemperature(0, 'Celsius', 'Fahrenheit'),
        closeTo(32.0, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(100, 'Celsius', 'Fahrenheit'),
        closeTo(212.0, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(0, 'Celsius', 'Kelvin'),
        closeTo(273.15, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(212, 'Fahrenheit', 'Celsius'),
        closeTo(100.0, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(32, 'Fahrenheit', 'Kelvin'),
        closeTo(273.15, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(373.15, 'Kelvin', 'Celsius'),
        closeTo(100.0, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(273.15, 'Kelvin', 'Fahrenheit'),
        closeTo(32.0, 1e-9),
      );
    });

    test('handles negative temperature values including -40 crossover', () {
      expect(
        ConversionService.convertTemperature(-40, 'Celsius', 'Fahrenheit'),
        closeTo(-40.0, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(-40, 'Fahrenheit', 'Celsius'),
        closeTo(-40.0, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(-273.15, 'Celsius', 'Kelvin'),
        closeTo(0.0, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(-459.67, 'Fahrenheit', 'Kelvin'),
        closeTo(0.0, 1e-6),
      );
    });

    test('handles decimal temperature inputs', () {
      expect(
        ConversionService.convertTemperature(36.6, 'Celsius', 'Fahrenheit'),
        closeTo(97.88, 1e-9),
      );
      expect(
        ConversionService.convertTemperature(98.6, 'Fahrenheit', 'Celsius'),
        closeTo(37.0, 1e-9),
      );
    });

    test('rejects temperatures below absolute zero', () {
      expect(
        () => ConversionService.convertTemperature(-1, 'Kelvin', 'Celsius'),
        throwsA(isA<ConversionException>()),
      );
      expect(
        () =>
            ConversionService.convertTemperature(-274, 'Celsius', 'Fahrenheit'),
        throwsA(isA<ConversionException>()),
      );
      expect(
        () => ConversionService.convertTemperature(-460, 'Fahrenheit', 'Kelvin'),
        throwsA(isA<ConversionException>()),
      );
    });
  });

  group('Same-unit conversion', () {
    test('returns identical value when source and target units match', () {
      expect(
        ConversionService.convertLength(42.5, 'Meter', 'Meter'),
        equals(42.5),
      );
      expect(
        ConversionService.convertWeight(19.75, 'Pound', 'Pound'),
        equals(19.75),
      );
      expect(
        ConversionService.convertTemperature(-18.2, 'Celsius', 'Celsius'),
        equals(-18.2),
      );
    });
  });

  group('Input parsing & invalid input handling', () {
    test('parses valid integer, decimal, signed, and whitespace strings', () {
      expect(ConversionService.parseInput(' 42 '), equals(42.0));
      expect(ConversionService.parseInput('-12.75'), equals(-12.75));
      expect(ConversionService.parseInput('.5'), equals(0.5));
      expect(ConversionService.parseInput('+10.'), equals(10.0));
      expect(ConversionService.parseInput('-0'), equals(0.0));
    });

    test('throws ConversionException for empty or malformed inputs', () {
      for (final invalid in ['', '   ', 'abc', '12.3.4', '--5', '12m', 'NaN']) {
        expect(
          () => ConversionService.parseInput(invalid),
          throwsA(isA<ConversionException>()),
          reason: 'Expected "$invalid" to be rejected.',
        );
      }
    });

    test('throws ConversionException for unsupported unit names', () {
      expect(
        () => ConversionService.convertLength(10, 'Lightyear', 'Meter'),
        throwsA(isA<ConversionException>()),
      );
      expect(
        () => ConversionService.convertWeight(10, 'Stone', 'Kilogram'),
        throwsA(isA<ConversionException>()),
      );
      expect(
        () => ConversionService.convertTemperature(10, 'Rankine', 'Celsius'),
        throwsA(isA<ConversionException>()),
      );
    });

    test('convertFromInput returns formatted ConversionResult with metadata', () {
      final result = ConversionService.convertFromInput(
        categoryType: ConversionCategoryType.length,
        rawInput: '2.5',
        fromUnit: 'Kilometer',
        toUnit: 'Meter',
      );
      expect(result.formattedInput, equals('2.5'));
      expect(result.formattedOutput, equals('2500'));
      expect(result.fromSymbol, equals('km'));
      expect(result.toSymbol, equals('m'));
      expect(result.unitRateLabel, contains('1 km = 1000 m'));
    });

    test('convertToAllUnits covers every unit in the category', () {
      final all = ConversionService.convertToAllUnits(
        categoryType: ConversionCategoryType.temperature,
        value: 0,
        fromUnit: 'Celsius',
      );
      expect(all['Celsius'], equals('0'));
      expect(all['Fahrenheit'], equals('32'));
      expect(all['Kelvin'], equals('273.15'));
    });

    test('formatNumber cleans trailing zeros and handles extreme values', () {
      expect(ConversionService.formatNumber(-0.0), equals('0'));
      expect(ConversionService.formatNumber(12.340000), equals('12.34'));
      expect(ConversionService.formatNumber(1000000), equals('1,000,000'));
      expect(ConversionService.formatNumber(0.0000001), contains('e-'));
    });
  });
}
