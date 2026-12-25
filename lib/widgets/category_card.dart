import 'package:material_ui/material_ui.dart';

import '../data/unit_data.dart';
import '../models/conversion_category.dart';

/// Premium interactive category card with staggered entrance, hover elevation,
/// and tap scale animation for the Home Dashboard.
class CategoryCard extends StatefulWidget {
  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    required this.entranceAnimation,
  });

  final ConversionCategory category;
  final VoidCallback onTap;
  final Animation<double> entranceAnimation;

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final previewSymbols = category.units.take(4).map((u) => u.symbol).toList();
    final extraCount = category.units.length - previewSymbols.length;

    return AnimatedBuilder(
      animation: widget.entranceAnimation,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(widget.entranceAnimation.value);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - t)),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() {
          _isHovered = false;
          _isPressed = false;
        }),
        child: AnimatedScale(
          scale: _isPressed
              ? 0.97
              : _isHovered
                  ? 1.015
                  : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: _isHovered
                    ? AppColors.royalBlue.withValues(alpha: 0.45)
                    : AppColors.borderGrey,
                width: _isHovered ? 1.4 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navyBlue.withValues(
                    alpha: _isHovered ? 0.12 : 0.06,
                  ),
                  blurRadius: _isHovered ? 28 : 18,
                  offset: Offset(0, _isHovered ? 12 : 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  onTapDown: _handleTapDown,
                  onTapUp: _handleTapUp,
                  onTapCancel: _handleTapCancel,
                  splashColor: AppColors.skyBlue.withValues(alpha: 0.18),
                  highlightColor: AppColors.skyTint.withValues(alpha: 0.55),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subtle top gradient accent bar.
                      Container(
                        height: 4,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              category.gradientStart,
                              AppColors.skyBlue,
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Hero(
                                  tag: 'category-icon-${category.type.name}',
                                  child: Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          category.gradientStart,
                                          category.gradientEnd,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: category.gradientStart
                                              .withValues(alpha: 0.28),
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      category.icon,
                                      color: AppColors.white,
                                      size: 27,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.skyTint,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.skyBlue.withValues(
                                        alpha: 0.45,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    '${category.units.length} units',
                                    style: const TextStyle(
                                      color: AppColors.royalBlue,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              category.title,
                              style: const TextStyle(
                                color: AppColors.navyBlue,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              category.subtitle,
                              style: const TextStyle(
                                color: AppColors.royalBlue,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              category.description,
                              style: const TextStyle(
                                color: AppColors.darkGrey,
                                fontSize: 13.5,
                                height: 1.48,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final symbol in previewSymbols)
                                        _UnitChip(label: symbol),
                                      if (extraCount > 0)
                                        _UnitChip(
                                          label: '+$extraCount',
                                          isMuted: true,
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: _isHovered
                                        ? AppColors.royalBlue
                                        : AppColors.lightGrey,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: AnimatedSlide(
                                    offset: _isHovered
                                        ? const Offset(0.08, 0)
                                        : Offset.zero,
                                    duration: const Duration(milliseconds: 200),
                                    child: Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 19,
                                      color: _isHovered
                                          ? AppColors.white
                                          : AppColors.navyBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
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
    );
  }
}

class _UnitChip extends StatelessWidget {
  const _UnitChip({
    required this.label,
    this.isMuted = false,
  });

  final String label;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.5, vertical: 4),
      decoration: BoxDecoration(
        color: isMuted
            ? AppColors.lightGrey
            : AppColors.lightGrey.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isMuted ? AppColors.darkGrey : AppColors.navyBlue,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
