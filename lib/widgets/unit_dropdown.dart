import 'package:material_ui/material_ui.dart';

import '../data/unit_data.dart';
import '../models/conversion_category.dart';

/// Animated, styled dropdown selector for source and target conversion units.
class UnitDropdown extends StatefulWidget {
  const UnitDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<UnitItem> units;
  final ValueChanged<String> onChanged;

  @override
  State<UnitDropdown> createState() => _UnitDropdownState();
}

class _UnitDropdownState extends State<UnitDropdown> {
  bool _isFocused = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final selectedItem = widget.units.firstWhere(
      (unit) => unit.name == widget.value,
      orElse: () => widget.units.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            widget.label,
            style: const TextStyle(
              color: AppColors.navyBlue,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Focus(
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: _isFocused
                    ? AppColors.white
                    : AppColors.lightGrey.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: _isFocused
                      ? AppColors.royalBlue
                      : _isHovered
                          ? AppColors.skyBlue
                          : AppColors.borderGrey,
                  width: _isFocused ? 1.6 : 1.0,
                ),
                boxShadow: _isFocused
                    ? [
                        BoxShadow(
                          color: AppColors.royalBlue.withValues(alpha: 0.14),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: widget.value,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(16),
                  dropdownColor: AppColors.white,
                  elevation: 6,
                  menuMaxHeight: 340,
                  icon: AnimatedRotation(
                    turns: _isFocused ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.skyTint,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.royalBlue,
                        size: 20,
                      ),
                    ),
                  ),
                  selectedItemBuilder: (context) {
                    return widget.units.map((unit) {
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.2),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: Row(
                          key: ValueKey(unit.name),
                          children: [
                            _SymbolBadge(
                              symbol: unit.symbol,
                              isSelected: true,
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    unit.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.navyBlue,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    selectedItem.name == unit.name
                                        ? unit.description
                                        : '',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.darkGrey,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  items: widget.units.map((unit) {
                    final isCurrent = unit.name == widget.value;
                    return DropdownMenuItem<String>(
                      value: unit.name,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            _SymbolBadge(
                              symbol: unit.symbol,
                              isSelected: isCurrent,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    unit.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isCurrent
                                          ? AppColors.royalBlue
                                          : AppColors.navyBlue,
                                      fontSize: 14.5,
                                      fontWeight: isCurrent
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    unit.description,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.darkGrey,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isCurrent)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.royalBlue,
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (next) {
                    if (next != null) widget.onChanged(next);
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SymbolBadge extends StatelessWidget {
  const _SymbolBadge({
    required this.symbol,
    required this.isSelected,
  });

  final String symbol;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 38),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.navyBlue : AppColors.lightGrey,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        symbol,
        style: TextStyle(
          color: isSelected ? AppColors.white : AppColors.navyBlue,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
