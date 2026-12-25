import 'package:material_ui/material_ui.dart';

/// Supported conversion categories in the application.
enum ConversionCategoryType {
  length,
  weight,
  temperature,
}

/// Metadata describing an individual measurement unit.
class UnitItem {
  const UnitItem({
    required this.name,
    required this.symbol,
    required this.description,
  });

  final String name;
  final String symbol;
  final String description;
}

/// Defines a conversion category shown on the home dashboard and
/// passed to the shared converter screen via constructor injection.
class ConversionCategory {
  const ConversionCategory({
    required this.type,
    required this.title,
    required this.shortTitle,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.units,
    required this.defaultFromUnit,
    required this.defaultToUnit,
    required this.accentColor,
    required this.gradientStart,
    required this.gradientEnd,
    required this.quickValues,
    required this.formulaSummary,
  });

  final ConversionCategoryType type;
  final String title;
  final String shortTitle;
  final String subtitle;
  final String description;
  final IconData icon;
  final List<UnitItem> units;
  final String defaultFromUnit;
  final String defaultToUnit;
  final Color accentColor;
  final Color gradientStart;
  final Color gradientEnd;
  final List<String> quickValues;
  final String formulaSummary;

  /// Returns all unit names in this category.
  List<String> get unitNames => units.map((unit) => unit.name).toList();
}

/// Encapsulates a successful, formatted unit conversion.
class ConversionResult {
  const ConversionResult({
    required this.inputValue,
    required this.convertedValue,
    required this.fromUnit,
    required this.toUnit,
    required this.fromSymbol,
    required this.toSymbol,
    required this.formattedInput,
    required this.formattedOutput,
    required this.formulaExplanation,
    required this.unitRateLabel,
  });

  final double inputValue;
  final double convertedValue;
  final String fromUnit;
  final String toUnit;
  final String fromSymbol;
  final String toSymbol;
  final String formattedInput;
  final String formattedOutput;
  final String formulaExplanation;
  final String unitRateLabel;
}

/// Exception thrown when a conversion request contains invalid input or units.
class ConversionException implements Exception {
  const ConversionException(this.message);

  final String message;

  @override
  String toString() => message;
}
