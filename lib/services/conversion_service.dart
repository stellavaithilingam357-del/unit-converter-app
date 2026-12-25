import '../data/unit_data.dart';
import '../models/conversion_category.dart';

/// Pure Dart conversion engine separated cleanly from UI widgets.
class ConversionService {
  ConversionService._();

  static const double _absoluteZeroKelvin = 0.0;
  static const double _absoluteZeroCelsius = -273.15;
  static const double _absoluteZeroFahrenheit = -459.67;
  static const double _tolerance = 1e-9;

  /// Parses and validates a raw numeric text input.
  static double parseInput(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      throw const ConversionException('Please enter a value to convert.');
    }

    // Allow integers, decimals, leading sign, and optional scientific notation.
    final validNumberPattern = RegExp(
      r'^[+-]?(\d+(\.\d*)?|\.\d+)([eE][+-]?\d+)?$',
    );
    if (!validNumberPattern.hasMatch(trimmed)) {
      throw const ConversionException(
        'Enter a valid numeric value (e.g., 42, -12.5, or 0.75).',
      );
    }

    final parsed = double.tryParse(trimmed);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      throw const ConversionException(
        'The entered number is too large or invalid.',
      );
    }

    return parsed == 0 ? 0.0 : parsed;
  }

  /// Converts a [value] of length from [fromUnit] to [toUnit].
  static double convertLength(double value, String fromUnit, String toUnit) {
    _validateFinite(value);
    if (value < 0) {
      throw const ConversionException(
        'Length cannot be negative. Enter 0 or a positive value.',
      );
    }

    final fromFactor = UnitData.lengthToMeter[fromUnit];
    final toFactor = UnitData.lengthToMeter[toUnit];
    if (fromFactor == null) {
      throw ConversionException('Unsupported length unit: "$fromUnit".');
    }
    if (toFactor == null) {
      throw ConversionException('Unsupported length unit: "$toUnit".');
    }

    if (fromUnit == toUnit) return value == 0 ? 0.0 : value;

    final inMeters = value * fromFactor;
    final result = inMeters / toFactor;
    _validateFinite(result);
    return result == 0 ? 0.0 : result;
  }

  /// Converts a [value] of weight/mass from [fromUnit] to [toUnit].
  static double convertWeight(double value, String fromUnit, String toUnit) {
    _validateFinite(value);
    if (value < 0) {
      throw const ConversionException(
        'Weight cannot be negative. Enter 0 or a positive value.',
      );
    }

    final fromFactor = UnitData.weightToKilogram[fromUnit];
    final toFactor = UnitData.weightToKilogram[toUnit];
    if (fromFactor == null) {
      throw ConversionException('Unsupported weight unit: "$fromUnit".');
    }
    if (toFactor == null) {
      throw ConversionException('Unsupported weight unit: "$toUnit".');
    }

    if (fromUnit == toUnit) return value == 0 ? 0.0 : value;

    final inKilograms = value * fromFactor;
    final result = inKilograms / toFactor;
    _validateFinite(result);
    return result == 0 ? 0.0 : result;
  }

  /// Converts a [value] of temperature from [fromUnit] to [toUnit].
  static double convertTemperature(
    double value,
    String fromUnit,
    String toUnit,
  ) {
    _validateFinite(value);

    const supported = {'Celsius', 'Fahrenheit', 'Kelvin'};
    if (!supported.contains(fromUnit)) {
      throw ConversionException('Unsupported temperature unit: "$fromUnit".');
    }
    if (!supported.contains(toUnit)) {
      throw ConversionException('Unsupported temperature unit: "$toUnit".');
    }

    _validatePhysicalTemperature(value, fromUnit);

    if (fromUnit == toUnit) return value == 0 ? 0.0 : value;

    // Convert source value to Celsius as the intermediate reference scale.
    final double celsius;
    switch (fromUnit) {
      case 'Celsius':
        celsius = value;
      case 'Fahrenheit':
        celsius = (value - 32.0) * 5.0 / 9.0;
      case 'Kelvin':
        celsius = value - 273.15;
      default:
        throw ConversionException('Unsupported temperature unit: "$fromUnit".');
    }

    final double result;
    switch (toUnit) {
      case 'Celsius':
        result = celsius;
      case 'Fahrenheit':
        result = (celsius * 9.0 / 5.0) + 32.0;
      case 'Kelvin':
        result = celsius + 273.15;
      default:
        throw ConversionException('Unsupported temperature unit: "$toUnit".');
    }

    _validateFinite(result);
    return result.abs() < 1e-12 ? 0.0 : result;
  }

  /// Converts a numeric [value] using the specified [categoryType].
  static double convertValue({
    required ConversionCategoryType categoryType,
    required double value,
    required String fromUnit,
    required String toUnit,
  }) {
    switch (categoryType) {
      case ConversionCategoryType.length:
        return convertLength(value, fromUnit, toUnit);
      case ConversionCategoryType.weight:
        return convertWeight(value, fromUnit, toUnit);
      case ConversionCategoryType.temperature:
        return convertTemperature(value, fromUnit, toUnit);
    }
  }

  /// Parses [rawInput], performs the conversion, and returns a rich
  /// [ConversionResult] ready for presentation.
  static ConversionResult convertFromInput({
    required ConversionCategoryType categoryType,
    required String rawInput,
    required String fromUnit,
    required String toUnit,
  }) {
    final inputValue = parseInput(rawInput);
    final convertedValue = convertValue(
      categoryType: categoryType,
      value: inputValue,
      fromUnit: fromUnit,
      toUnit: toUnit,
    );

    final fromSymbol = UnitData.getSymbol(categoryType, fromUnit);
    final toSymbol = UnitData.getSymbol(categoryType, toUnit);

    return ConversionResult(
      inputValue: inputValue,
      convertedValue: convertedValue,
      fromUnit: fromUnit,
      toUnit: toUnit,
      fromSymbol: fromSymbol,
      toSymbol: toSymbol,
      formattedInput: formatNumber(inputValue),
      formattedOutput: formatNumber(convertedValue),
      formulaExplanation: _buildFormulaExplanation(
        categoryType: categoryType,
        fromUnit: fromUnit,
        toUnit: toUnit,
        fromSymbol: fromSymbol,
        toSymbol: toSymbol,
      ),
      unitRateLabel: _buildUnitRateLabel(
        categoryType: categoryType,
        fromUnit: fromUnit,
        toUnit: toUnit,
        fromSymbol: fromSymbol,
        toSymbol: toSymbol,
      ),
    );
  }

  /// Computes conversion results from [fromUnit] into every unit of the category.
  static Map<String, String> convertToAllUnits({
    required ConversionCategoryType categoryType,
    required double value,
    required String fromUnit,
  }) {
    final category = UnitData.getCategory(categoryType);
    final results = <String, String>{};
    for (final unit in category.units) {
      final converted = convertValue(
        categoryType: categoryType,
        value: value,
        fromUnit: fromUnit,
        toUnit: unit.name,
      );
      results[unit.name] = formatNumber(converted);
    }
    return results;
  }

  /// Formats a numeric value cleanly for display, removing trailing zeros and
  /// switching to scientific notation only for extreme magnitudes.
  static String formatNumber(double value) {
    if (value.isNaN || value.isInfinite) {
      throw const ConversionException('Result is outside representable range.');
    }

    if (value == 0 || value.abs() < 1e-12) {
      return '0';
    }

    final absValue = value.abs();
    if (absValue >= 1e12 || absValue < 1e-6) {
      final exp = value.toStringAsExponential(4);
      return exp.replaceAllMapped(
        RegExp(r'\.?0+e'),
        (match) => 'e',
      );
    }

    final fixed = value.toStringAsFixed(absValue >= 1000 ? 4 : 6);
    var cleaned = fixed.replaceFirst(RegExp(r'\.?0+$'), '');
    if (cleaned == '-0') cleaned = '0';

    // Add thin grouping commas to the integer part for readability on large numbers.
    final isNegative = cleaned.startsWith('-');
    final unsigned = isNegative ? cleaned.substring(1) : cleaned;
    final parts = unsigned.split('.');
    final intPart = parts[0];
    if (intPart.length > 4) {
      final buffer = StringBuffer();
      for (var i = 0; i < intPart.length; i++) {
        if (i > 0 && (intPart.length - i) % 3 == 0) {
          buffer.write(',');
        }
        buffer.write(intPart[i]);
      }
      final grouped = parts.length > 1 ? '$buffer.${parts[1]}' : '$buffer';
      return isNegative ? '-$grouped' : grouped;
    }

    return cleaned;
  }

  static void _validateFinite(double value) {
    if (value.isNaN || value.isInfinite) {
      throw const ConversionException('Please enter a finite numeric value.');
    }
  }

  static void _validatePhysicalTemperature(double value, String unit) {
    switch (unit) {
      case 'Kelvin':
        if (value < _absoluteZeroKelvin - _tolerance) {
          throw const ConversionException(
            'Temperature cannot be below absolute zero (0 K).',
          );
        }
      case 'Celsius':
        if (value < _absoluteZeroCelsius - _tolerance) {
          throw const ConversionException(
            'Temperature cannot be below absolute zero (-273.15 °C).',
          );
        }
      case 'Fahrenheit':
        if (value < _absoluteZeroFahrenheit - _tolerance) {
          throw const ConversionException(
            'Temperature cannot be below absolute zero (-459.67 °F).',
          );
        }
    }
  }

  static String _buildUnitRateLabel({
    required ConversionCategoryType categoryType,
    required String fromUnit,
    required String toUnit,
    required String fromSymbol,
    required String toSymbol,
  }) {
    if (fromUnit == toUnit) {
      return '1 $fromSymbol = 1 $toSymbol';
    }

    if (categoryType == ConversionCategoryType.temperature) {
      final oneConverted = convertTemperature(1, fromUnit, toUnit);
      return '1 $fromSymbol corresponds to ${formatNumber(oneConverted)} $toSymbol';
    }

    final factor = convertValue(
      categoryType: categoryType,
      value: 1,
      fromUnit: fromUnit,
      toUnit: toUnit,
    );
    return '1 $fromSymbol = ${formatNumber(factor)} $toSymbol';
  }

  static String _buildFormulaExplanation({
    required ConversionCategoryType categoryType,
    required String fromUnit,
    required String toUnit,
    required String fromSymbol,
    required String toSymbol,
  }) {
    if (fromUnit == toUnit) {
      return 'Same unit selected — output equals input.';
    }

    if (categoryType == ConversionCategoryType.temperature) {
      return switch ('$fromUnit->$toUnit') {
        'Celsius->Fahrenheit' => '(°C × 9/5) + 32 = °F',
        'Celsius->Kelvin' => '°C + 273.15 = K',
        'Fahrenheit->Celsius' => '(°F − 32) × 5/9 = °C',
        'Fahrenheit->Kelvin' => '(°F − 32) × 5/9 + 273.15 = K',
        'Kelvin->Celsius' => 'K − 273.15 = °C',
        'Kelvin->Fahrenheit' => '(K − 273.15) × 9/5 + 32 = °F',
        _ => '$fromSymbol → $toSymbol',
      };
    }

    final factor = convertValue(
      categoryType: categoryType,
      value: 1,
      fromUnit: fromUnit,
      toUnit: toUnit,
    );
    return 'Multiply $fromSymbol by ${formatNumber(factor)} to get $toSymbol';
  }
}
