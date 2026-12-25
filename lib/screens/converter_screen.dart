import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/unit_data.dart';
import '../models/conversion_category.dart';
import '../services/conversion_service.dart';
import '../widgets/result_card.dart';
import '../widgets/unit_dropdown.dart';

/// Shared, reusable converter screen for Length, Weight, and Temperature.
/// Receives the active [ConversionCategory] through its constructor.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({
    super.key,
    required this.category,
  });

  final ConversionCategory category;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen>
    with TickerProviderStateMixin {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();

  late String _fromUnit;
  late String _toUnit;

  ConversionResult? _result;
  Map<String, String> _allUnitValues = const {};
  String? _errorMessage;
  bool _isConverting = false;
  bool _convertButtonPressed = false;
  bool _inputFocused = false;
  double _swapTurns = 0.0;

  late final AnimationController _entranceController;
  late final Animation<double> _cardFade;
  late final Animation<double> _cardSlide;

  @override
  void initState() {
    super.initState();
    _fromUnit = widget.category.defaultFromUnit;
    _toUnit = widget.category.defaultToUnit;

    _inputFocusNode.addListener(() {
      if (mounted) {
        setState(() => _inputFocused = _inputFocusNode.hasFocus);
      }
    });

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _cardFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _cardSlide = Tween<double>(begin: 20, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocusNode.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _performConversion({bool withTransitionDelay = false}) async {
    final rawText = _inputController.text;

    if (withTransitionDelay) {
      setState(() {
        _isConverting = true;
        _errorMessage = null;
      });
      await Future<void>.delayed(const Duration(milliseconds: 140));
      if (!mounted) return;
    }

    try {
      final result = ConversionService.convertFromInput(
        categoryType: widget.category.type,
        rawInput: rawText,
        fromUnit: _fromUnit,
        toUnit: _toUnit,
      );
      final allValues = ConversionService.convertToAllUnits(
        categoryType: widget.category.type,
        value: result.inputValue,
        fromUnit: _fromUnit,
      );

      setState(() {
        _result = result;
        _allUnitValues = allValues;
        _errorMessage = null;
        _isConverting = false;
      });
    } on ConversionException catch (error) {
      setState(() {
        _result = null;
        _allUnitValues = const {};
        _errorMessage = error.message;
        _isConverting = false;
      });
    }
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
      _swapTurns += 0.5;
    });

    if (_inputController.text.trim().isNotEmpty) {
      _performConversion();
    }
  }

  void _resetConverter() {
    _inputFocusNode.unfocus();
    setState(() {
      _inputController.clear();
      _fromUnit = widget.category.defaultFromUnit;
      _toUnit = widget.category.defaultToUnit;
      _result = null;
      _allUnitValues = const {};
      _errorMessage = null;
      _isConverting = false;
    });
  }

  void _applyQuickValue(String value) {
    _inputController.text = value;
    _inputController.selection = TextSelection.fromPosition(
      TextPosition(offset: value.length),
    );
    _performConversion();
  }

  void _handleInputChanged(String _) {
    // Clear stale error immediately as the user corrects input.
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final fromItem = UnitData.getUnitItem(category.type, _fromUnit);

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: Column(
        children: [
          _ConverterHeader(
            category: category,
            onBack: () => Navigator.of(context).pop(),
            onReset: _resetConverter,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                final horizontalPadding = isWide ? 36.0 : 18.0;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 22,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: AnimatedBuilder(
                        animation: _entranceController,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _cardFade.value,
                            child: Transform.translate(
                              offset: Offset(0, _cardSlide.value),
                              child: child,
                            ),
                          );
                        },
                        child: isWide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 11,
                                    child: _buildInputPanel(fromItem),
                                  ),
                                  const SizedBox(width: 22),
                                  Expanded(
                                    flex: 10,
                                    child: Column(
                                      children: [
                                        ResultCard(
                                          category: category,
                                          result: _result,
                                          errorMessage: _errorMessage,
                                          isConverting: _isConverting,
                                        ),
                                        const SizedBox(height: 18),
                                        _AllUnitsComparisonCard(
                                          category: category,
                                          fromUnit: _fromUnit,
                                          fromSymbol: fromItem.symbol,
                                          inputFormatted:
                                              _result?.formattedInput,
                                          allValues: _allUnitValues,
                                          activeToUnit: _toUnit,
                                          onSelectUnit: (unitName) {
                                            setState(() => _toUnit = unitName);
                                            if (_inputController.text
                                                .trim()
                                                .isNotEmpty) {
                                              _performConversion();
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  _buildInputPanel(fromItem),
                                  const SizedBox(height: 18),
                                  ResultCard(
                                    category: category,
                                    result: _result,
                                    errorMessage: _errorMessage,
                                    isConverting: _isConverting,
                                  ),
                                  const SizedBox(height: 18),
                                  _AllUnitsComparisonCard(
                                    category: category,
                                    fromUnit: _fromUnit,
                                    fromSymbol: fromItem.symbol,
                                    inputFormatted: _result?.formattedInput,
                                    allValues: _allUnitValues,
                                    activeToUnit: _toUnit,
                                    onSelectUnit: (unitName) {
                                      setState(() => _toUnit = unitName);
                                      if (_inputController.text
                                          .trim()
                                          .isNotEmpty) {
                                        _performConversion();
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputPanel(UnitItem fromItem) {
    final category = widget.category;
    final allowsNegative = category.type == ConversionCategoryType.temperature;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderGrey),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyBlue.withValues(alpha: 0.06),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                const Text(
                  'Enter Value',
                  style: TextStyle(
                    color: AppColors.navyBlue,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.skyTint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    allowsNegative
                        ? 'Decimals & negative allowed'
                        : '0 or positive values',
                    style: const TextStyle(
                      color: AppColors.royalBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _inputFocused
                  ? AppColors.white
                  : AppColors.lightGrey.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _errorMessage != null
                    ? AppColors.errorRed
                    : _inputFocused
                        ? AppColors.royalBlue
                        : AppColors.borderGrey,
                width: _inputFocused || _errorMessage != null ? 1.6 : 1.0,
              ),
              boxShadow: _inputFocused
                  ? [
                      BoxShadow(
                        color: AppColors.royalBlue.withValues(alpha: 0.14),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    focusNode: _inputFocusNode,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9.\-+eE]'),
                      ),
                    ],
                    onChanged: _handleInputChanged,
                    onSubmitted: (_) =>
                        _performConversion(withTransitionDelay: true),
                    style: const TextStyle(
                      color: AppColors.navyBlue,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                    decoration: InputDecoration(
                      hintText: allowsNegative ? 'e.g. -12.5' : 'e.g. 125.5',
                      hintStyle: const TextStyle(
                        color: AppColors.mediumGrey,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                if (_inputController.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear value',
                    onPressed: () {
                      setState(() {
                        _inputController.clear();
                        _errorMessage = null;
                        _result = null;
                        _allUnitValues = const {};
                      });
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.darkGrey,
                      size: 20,
                    ),
                  ),
                Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.navyBlue,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    fromItem.symbol,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Quick preset value chips.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Presets:',
                style: TextStyle(
                  color: AppColors.darkGrey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              for (final preset in category.quickValues)
                _PresetChip(
                  label: '$preset ${fromItem.symbol}',
                  onTap: () => _applyQuickValue(preset),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const Divider(color: AppColors.borderGrey, height: 1),
          const SizedBox(height: 20),
          // Source unit dropdown.
          UnitDropdown(
            label: 'FROM UNIT',
            value: _fromUnit,
            units: category.units,
            onChanged: (next) {
              setState(() => _fromUnit = next);
              if (_inputController.text.trim().isNotEmpty) {
                _performConversion();
              }
            },
          ),
          const SizedBox(height: 10),
          // Animated Swap button centered between dropdowns.
          Center(
            child: Row(
              children: [
                const Expanded(child: Divider(color: AppColors.borderGrey)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Tooltip(
                    message: 'Swap units',
                    child: Material(
                      color: AppColors.white,
                      shape: const CircleBorder(),
                      elevation: 2,
                      shadowColor: AppColors.navyBlue.withValues(alpha: 0.16),
                      child: InkWell(
                        onTap: _swapUnits,
                        customBorder: const CircleBorder(),
                        splashColor: AppColors.skyBlue.withValues(alpha: 0.3),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.royalBlue.withValues(alpha: 0.35),
                              width: 1.4,
                            ),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.white, AppColors.skyTint],
                            ),
                          ),
                          child: AnimatedRotation(
                            turns: _swapTurns,
                            duration: const Duration(milliseconds: 360),
                            curve: Curves.easeOutBack,
                            child: const Icon(
                              Icons.swap_vert_rounded,
                              color: AppColors.royalBlue,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Expanded(child: Divider(color: AppColors.borderGrey)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // Target unit dropdown.
          UnitDropdown(
            label: 'TO UNIT',
            value: _toUnit,
            units: category.units,
            onChanged: (next) {
              setState(() => _toUnit = next);
              if (_inputController.text.trim().isNotEmpty) {
                _performConversion();
              }
            },
          ),
          const SizedBox(height: 24),
          // Primary Convert and Secondary Clear/Reset action buttons.
          Row(
            children: [
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onTapDown: (_) =>
                      setState(() => _convertButtonPressed = true),
                  onTapUp: (_) => setState(() => _convertButtonPressed = false),
                  onTapCancel: () =>
                      setState(() => _convertButtonPressed = false),
                  child: AnimatedScale(
                    scale: _convertButtonPressed ? 0.97 : 1.0,
                    duration: const Duration(milliseconds: 120),
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            category.gradientStart,
                            category.gradientEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: category.gradientStart.withValues(alpha: 0.3),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          onTap: () {
                            _inputFocusNode.unfocus();
                            _performConversion(withTransitionDelay: true);
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.sync_alt_rounded,
                                color: AppColors.white,
                                size: 20,
                              ),
                              SizedBox(width: 9),
                              Text(
                                'Convert',
                                style: TextStyle(
                                  color: AppColors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _resetConverter,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.navyBlue,
                      backgroundColor: AppColors.white,
                      side: const BorderSide(
                        color: AppColors.borderGrey,
                        width: 1.3,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 19),
                    label: const Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConverterHeader extends StatelessWidget {
  const _ConverterHeader({
    required this.category,
    required this.onBack,
    required this.onReset,
  });

  final ConversionCategory category;
  final VoidCallback onBack;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [category.gradientStart, category.gradientEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyBlue.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Row(
                children: [
                  Material(
                    color: AppColors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(13),
                    child: InkWell(
                      onTap: onBack,
                      borderRadius: BorderRadius.circular(13),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Hero(
                    tag: 'category-icon-${category.type.name}',
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Icon(
                        category.icon,
                        color: AppColors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${category.subtitle}  •  ${category.units.length} units',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.8),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Clear & reset',
                    child: Material(
                      color: AppColors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                      child: InkWell(
                        onTap: onReset,
                        borderRadius: BorderRadius.circular(13),
                        child: const SizedBox(
                          width: 44,
                          height: 44,
                          child: Icon(
                            Icons.restart_alt_rounded,
                            color: AppColors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.skyTint,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10.5, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.skyBlue.withValues(alpha: 0.45),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.royalBlue,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _AllUnitsComparisonCard extends StatelessWidget {
  const _AllUnitsComparisonCard({
    required this.category,
    required this.fromUnit,
    required this.fromSymbol,
    required this.inputFormatted,
    required this.allValues,
    required this.activeToUnit,
    required this.onSelectUnit,
  });

  final ConversionCategory category;
  final String fromUnit;
  final String fromSymbol;
  final String? inputFormatted;
  final Map<String, String> allValues;
  final String activeToUnit;
  final ValueChanged<String> onSelectUnit;

  @override
  Widget build(BuildContext context) {
    final hasResults = inputFormatted != null && allValues.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderGrey),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyBlue.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.format_list_bulleted_rounded,
                size: 18,
                color: AppColors.royalBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hasResults
                      ? 'Equivalent Values for $inputFormatted $fromSymbol'
                      : 'Available ${category.shortTitle} Units',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navyBlue,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < category.units.length; i++) ...[
            _UnitComparisonRow(
              unit: category.units[i],
              valueText: hasResults ? allValues[category.units[i].name] : null,
              isActiveTarget: category.units[i].name == activeToUnit,
              isSource: category.units[i].name == fromUnit,
              onTap: () => onSelectUnit(category.units[i].name),
            ),
            if (i < category.units.length - 1) const SizedBox(height: 7),
          ],
        ],
      ),
    );
  }
}

class _UnitComparisonRow extends StatelessWidget {
  const _UnitComparisonRow({
    required this.unit,
    required this.valueText,
    required this.isActiveTarget,
    required this.isSource,
    required this.onTap,
  });

  final UnitItem unit;
  final String? valueText;
  final bool isActiveTarget;
  final bool isSource;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActiveTarget
          ? AppColors.skyTint
          : AppColors.lightGrey.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActiveTarget
                  ? AppColors.royalBlue.withValues(alpha: 0.45)
                  : AppColors.borderGrey,
            ),
          ),
          child: Row(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 36),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: isActiveTarget
                      ? AppColors.royalBlue
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: isActiveTarget
                      ? null
                      : Border.all(color: AppColors.borderGrey),
                ),
                alignment: Alignment.center,
                child: Text(
                  unit.symbol,
                  style: TextStyle(
                    color: isActiveTarget
                        ? AppColors.white
                        : AppColors.navyBlue,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  unit.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.navyBlue,
                    fontSize: 13.5,
                    fontWeight:
                        isActiveTarget ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              if (valueText != null)
                Flexible(
                  child: Text(
                    '$valueText ${unit.symbol}',
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isActiveTarget
                          ? AppColors.royalBlue
                          : isSource
                              ? AppColors.darkGrey
                              : AppColors.navyBlue,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else
                Text(
                  unit.description,
                  style: const TextStyle(
                    color: AppColors.darkGrey,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
