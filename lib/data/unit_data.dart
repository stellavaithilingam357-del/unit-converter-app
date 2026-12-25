import 'package:material_ui/material_ui.dart';

import '../models/conversion_category.dart';

/// Application color palette defined by the brand identity.
class AppColors {
  AppColors._();

  static const Color navyBlue = Color(0xFF142D4E);
  static const Color royalBlue = Color(0xFF2563B8);
  static const Color skyBlue = Color(0xFF8ABCF0);
  static const Color lightGrey = Color(0xFFF1F3F6);
  static const Color mediumGrey = Color(0xFFAEB6C2);
  static const Color darkGrey = Color(0xFF626B78);
  static const Color white = Color(0xFFFFFFFF);

  // Tonal supporting shades derived from the core palette.
  static const Color deepNavy = Color(0xFF0E213A);
  static const Color royalBlueDark = Color(0xFF1B4B8F);
  static const Color skyTint = Color(0xFFEAF2FC);
  static const Color borderGrey = Color(0xFFDDE3EC);
  static const Color errorRed = Color(0xFFC62828);
  static const Color errorBackground = Color(0xFFFDECEC);
  static const Color errorBorder = Color(0xFFF3C6C6);
  static const Color successGreen = Color(0xFF1E7E52);
}

/// Static catalog of conversion categories, units, and exact base factors.
class UnitData {
  UnitData._();

  /// Base unit: Meter (m). Each value is how many meters equal 1 unit.
  static const Map<String, double> lengthToMeter = {
    'Meter': 1.0,
    'Kilometer': 1000.0,
    'Centimeter': 0.01,
    'Millimeter': 0.001,
    'Mile': 1609.344,
    'Foot': 0.3048,
    'Inch': 0.0254,
  };

  /// Base unit: Kilogram (kg). Each value is how many kilograms equal 1 unit.
  static const Map<String, double> weightToKilogram = {
    'Kilogram': 1.0,
    'Gram': 0.001,
    'Milligram': 0.000001,
    'Pound': 0.45359237,
    'Ounce': 0.028349523125,
  };

  static const List<UnitItem> lengthUnits = [
    UnitItem(name: 'Meter', symbol: 'm', description: 'SI base unit'),
    UnitItem(name: 'Kilometer', symbol: 'km', description: '1,000 meters'),
    UnitItem(name: 'Centimeter', symbol: 'cm', description: '0.01 meters'),
    UnitItem(name: 'Millimeter', symbol: 'mm', description: '0.001 meters'),
    UnitItem(name: 'Mile', symbol: 'mi', description: '1,609.344 meters'),
    UnitItem(name: 'Foot', symbol: 'ft', description: '12 inches'),
    UnitItem(name: 'Inch', symbol: 'in', description: '2.54 centimeters'),
  ];

  static const List<UnitItem> weightUnits = [
    UnitItem(name: 'Kilogram', symbol: 'kg', description: 'SI base unit'),
    UnitItem(name: 'Gram', symbol: 'g', description: '0.001 kilograms'),
    UnitItem(name: 'Milligram', symbol: 'mg', description: '0.000001 kilograms'),
    UnitItem(name: 'Pound', symbol: 'lb', description: '16 ounces'),
    UnitItem(name: 'Ounce', symbol: 'oz', description: '28.3495 grams'),
  ];

  static const List<UnitItem> temperatureUnits = [
    UnitItem(name: 'Celsius', symbol: '°C', description: 'Water freezes at 0°'),
    UnitItem(
      name: 'Fahrenheit',
      symbol: '°F',
      description: 'Water freezes at 32°',
    ),
    UnitItem(name: 'Kelvin', symbol: 'K', description: 'Absolute scale'),
  ];

  static const List<ConversionCategory> categories = [
    ConversionCategory(
      type: ConversionCategoryType.length,
      title: 'Length Converter',
      shortTitle: 'Length',
      subtitle: 'Distance & Dimensions',
      description:
          'Convert seamlessly between metric and imperial distances from millimeters to miles.',
      icon: Icons.straighten_rounded,
      units: lengthUnits,
      defaultFromUnit: 'Meter',
      defaultToUnit: 'Kilometer',
      accentColor: AppColors.royalBlue,
      gradientStart: Color(0xFF2563B8),
      gradientEnd: Color(0xFF142D4E),
      quickValues: ['1', '10', '100', '1000'],
      formulaSummary: 'Metric & Imperial',
    ),
    ConversionCategory(
      type: ConversionCategoryType.weight,
      title: 'Weight Converter',
      shortTitle: 'Weight',
      subtitle: 'Mass & Load',
      description:
          'Accurate conversions across milligrams, grams, kilograms, pounds, and ounces.',
      icon: Icons.scale_rounded,
      units: weightUnits,
      defaultFromUnit: 'Kilogram',
      defaultToUnit: 'Pound',
      accentColor: Color(0xFF1D4E96),
      gradientStart: Color(0xFF1F57A6),
      gradientEnd: Color(0xFF142D4E),
      quickValues: ['0.5', '1', '5', '100'],
      formulaSummary: 'SI & Avoirdupois',
    ),
    ConversionCategory(
      type: ConversionCategoryType.temperature,
      title: 'Temperature Converter',
      shortTitle: 'Temperature',
      subtitle: 'Thermal Scales',
      description:
          'Switch between Celsius, Fahrenheit, and Kelvin with full negative and zero-point support.',
      icon: Icons.thermostat_rounded,
      units: temperatureUnits,
      defaultFromUnit: 'Celsius',
      defaultToUnit: 'Fahrenheit',
      accentColor: Color(0xFF2F72CC),
      gradientStart: Color(0xFF2E74D1),
      gradientEnd: Color(0xFF173A66),
      quickValues: ['-40', '0', '25', '100'],
      formulaSummary: 'Celsius, °F & Kelvin',
    ),
  ];

  /// Retrieves a category definition by its enum type.
  static ConversionCategory getCategory(ConversionCategoryType type) {
    return categories.firstWhere((category) => category.type == type);
  }

  /// Retrieves the [UnitItem] matching [unitName] within [type].
  static UnitItem getUnitItem(ConversionCategoryType type, String unitName) {
    final category = getCategory(type);
    return category.units.firstWhere(
      (unit) => unit.name == unitName,
      orElse: () => throw ConversionException('Unsupported unit: "$unitName".'),
    );
  }

  /// Returns the exact symbol for a given unit name inside [type].
  static String getSymbol(ConversionCategoryType type, String unitName) {
    return getUnitItem(type, unitName).symbol;
  }
}
