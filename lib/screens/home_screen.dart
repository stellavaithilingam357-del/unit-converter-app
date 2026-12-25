import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../data/unit_data.dart';
import '../models/conversion_category.dart';
import '../widgets/category_card.dart';
import 'converter_screen.dart';

/// Main dashboard screen displaying the brand header, animated hero banner,
/// responsive category cards, quick reference strip, and footer.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _ambientController;

  late final Animation<double> _headerFade;
  late final Animation<double> _heroFade;
  late final Animation<double> _heroSlide;
  late final List<Animation<double>> _cardAnimations;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);

    _headerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );

    _heroFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.10, 0.50, curve: Curves.easeOut),
    );

    _heroSlide = Tween<double>(begin: 24, end: 0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.10, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _cardAnimations = List<Animation<double>>.generate(
      UnitData.categories.length,
      (index) {
        final start = 0.28 + (index * 0.12);
        final end = (start + 0.42).clamp(0.0, 1.0);
        return CurvedAnimation(
          parent: _entranceController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        );
      },
    );

    _footerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.68, 1.0, curve: Curves.easeOut),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  void _openCategory(ConversionCategory category) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondaryAnimation) {
          return ConverterScreen(category: category);
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final slide = Tween<Offset>(
            begin: const Offset(0.06, 0.02),
            end: Offset.zero,
          ).animate(curved);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      body: Stack(
        children: [
          // Subtle animated background accents.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientController,
                builder: (context, _) {
                  final drift = (_ambientController.value - 0.5) * 28;
                  return CustomPaint(
                    painter: _AmbientBackdropPainter(drift: drift),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final isDesktop = width >= 960;
                final isTablet = width >= 680 && width < 960;
                final horizontalPadding = isDesktop
                    ? 40.0
                    : isTablet
                        ? 28.0
                        : 18.0;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeTransition(
                            opacity: _headerFade,
                            child: _BrandHeader(isCompact: width < 480),
                          ),
                          const SizedBox(height: 22),
                          AnimatedBuilder(
                            animation: _entranceController,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _heroFade.value,
                                child: Transform.translate(
                                  offset: Offset(0, _heroSlide.value),
                                  child: child,
                                ),
                              );
                            },
                            child: _HeroBanner(
                              ambientAnimation: _ambientController,
                              isWide: width >= 760,
                              onQuickStart: () =>
                                  _openCategory(UnitData.categories.first),
                            ),
                          ),
                          const SizedBox(height: 30),
                          FadeTransition(
                            opacity: _heroFade,
                            child: const _SectionHeading(
                              title: 'Conversion Categories',
                              subtitle:
                                  'Choose a measurement domain to open the shared precision converter.',
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildCategoriesLayout(
                            isDesktop: isDesktop,
                            isTablet: isTablet,
                          ),
                          const SizedBox(height: 28),
                          FadeTransition(
                            opacity: _footerFade,
                            child: const _QuickReferenceStrip(),
                          ),
                          const SizedBox(height: 30),
                          FadeTransition(
                            opacity: _footerFade,
                            child: const _DashboardFooter(),
                          ),
                          const SizedBox(height: 8),
                        ],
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

  Widget _buildCategoriesLayout({
    required bool isDesktop,
    required bool isTablet,
  }) {
    final categories = UnitData.categories;

    if (isDesktop) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < categories.length; i++) ...[
              Expanded(
                child: CategoryCard(
                  category: categories[i],
                  entranceAnimation: _cardAnimations[i],
                  onTap: () => _openCategory(categories[i]),
                ),
              ),
              if (i < categories.length - 1) const SizedBox(width: 20),
            ],
          ],
        ),
      );
    }

    if (isTablet) {
      return Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: CategoryCard(
                    category: categories[0],
                    entranceAnimation: _cardAnimations[0],
                    onTap: () => _openCategory(categories[0]),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: CategoryCard(
                    category: categories[1],
                    entranceAnimation: _cardAnimations[1],
                    onTap: () => _openCategory(categories[1]),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CategoryCard(
            category: categories[2],
            entranceAnimation: _cardAnimations[2],
            onTap: () => _openCategory(categories[2]),
          ),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < categories.length; i++) ...[
          CategoryCard(
            category: categories[i],
            entranceAnimation: _cardAnimations[i],
            onTap: () => _openCategory(categories[i]),
          ),
          if (i < categories.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Custom geometric brand logo mark.
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.royalBlue, AppColors.navyBlue],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.navyBlue.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.swap_horiz_rounded,
            color: AppColors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'UNIT CONVERTER',
                style: TextStyle(
                  color: AppColors.navyBlue,
                  fontSize: isCompact ? 17 : 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 1),
              const Text(
                'Precision Measurement Suite',
                style: TextStyle(
                  color: AppColors.darkGrey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (!isCompact)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.borderGrey),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navyBlue.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: AppColors.royalBlue,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  'Exact Math Engine',
                  style: TextStyle(
                    color: AppColors.navyBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.ambientAnimation,
    required this.isWide,
    required this.onQuickStart,
  });

  final Animation<double> ambientAnimation;
  final bool isWide;
  final VoidCallback onQuickStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.royalBlue,
            AppColors.royalBlueDark,
            AppColors.navyBlue,
          ],
          stops: [0.0, 0.48, 1.0],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyBlue.withValues(alpha: 0.24),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            // Animated ambient radial highlight orbs.
            AnimatedBuilder(
              animation: ambientAnimation,
              builder: (context, _) {
                final t = ambientAnimation.value;
                return Positioned(
                  top: -50 + (t * 18),
                  right: -30 - (t * 14),
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.skyBlue.withValues(alpha: 0.36),
                          AppColors.skyBlue.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            AnimatedBuilder(
              animation: ambientAnimation,
              builder: (context, _) {
                final t = ambientAnimation.value;
                return Positioned(
                  bottom: -85 - (t * 12),
                  left: 110 + (t * 24),
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.white.withValues(alpha: 0.14),
                          AppColors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.all(isWide ? 34 : 24),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _HeroCopy(onQuickStart: onQuickStart),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          flex: 4,
                          child: _HeroGlassMetrics(
                            ambientAnimation: ambientAnimation,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroCopy(onQuickStart: onQuickStart),
                        const SizedBox(height: 22),
                        const Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _GlassPill(
                              icon: Icons.grid_view_rounded,
                              label: '3 Categories',
                            ),
                            _GlassPill(
                              icon: Icons.straighten_rounded,
                              label: '15 Units',
                            ),
                            _GlassPill(
                              icon: Icons.bolt_rounded,
                              label: 'Instant Results',
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onQuickStart});

  final VoidCallback onQuickStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.28),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.waving_hand_rounded,
                size: 14,
                color: AppColors.skyBlue,
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'WELCOME TO YOUR DASHBOARD',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Convert units with clarity and precision.',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.18,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Fast, accurate length, weight, and temperature conversions unified in a single streamlined workspace with instant validation and formula insights.',
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.84),
            fontSize: 14.2,
            height: 1.52,
          ),
        ),
        const SizedBox(height: 22),
        Material(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          elevation: 0,
          child: InkWell(
            onTap: onQuickStart,
            borderRadius: BorderRadius.circular(14),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Start Converting',
                    style: TextStyle(
                      color: AppColors.navyBlue,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.royalBlue,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroGlassMetrics extends StatelessWidget {
  const _HeroGlassMetrics({required this.ambientAnimation});

  final Animation<double> ambientAnimation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ambientAnimation,
      builder: (context, child) {
        final dy = (ambientAnimation.value - 0.5) * 6;
        return Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.24),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.analytics_outlined,
                      color: AppColors.skyBlue,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Suite Overview',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(value: '3', label: 'Categories'),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _MetricTile(value: '15', label: 'Total Units'),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                _MetricRow(
                  icon: Icons.check_circle_outline_rounded,
                  text: 'Decimal, zero & negative temperature safe',
                ),
                SizedBox(height: 6),
                _MetricRow(
                  icon: Icons.swap_calls_rounded,
                  text: 'Shared converter with instant unit swap',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.78),
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.skyBlue),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.86),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.skyBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.navyBlue,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.darkGrey,
            fontSize: 13.8,
          ),
        ),
      ],
    );
  }
}

class _QuickReferenceStrip extends StatelessWidget {
  const _QuickReferenceStrip();

  @override
  Widget build(BuildContext context) {
    const references = [
      (icon: Icons.straighten_rounded, label: 'Length', value: '1 km = 0.6214 mi'),
      (icon: Icons.scale_rounded, label: 'Weight', value: '1 kg = 2.2046 lb'),
      (icon: Icons.thermostat_rounded, label: 'Temp', value: '0 °C = 32 °F'),
      (icon: Icons.thermostat_auto_rounded, label: 'Equal Point', value: '-40 °C = -40 °F'),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderGrey),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyBlue.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.bookmark_border_rounded,
                size: 18,
                color: AppColors.royalBlue,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Quick Reference Benchmarks',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.navyBlue,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final item in references)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightGrey,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderGrey),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(item.icon, size: 15, color: AppColors.royalBlue),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${item.label}: ',
                                style: const TextStyle(
                                  color: AppColors.darkGrey,
                                  fontSize: 12.2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text: item.value,
                                style: const TextStyle(
                                  color: AppColors.navyBlue,
                                  fontSize: 12.4,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardFooter extends StatelessWidget {
  const _DashboardFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderGrey)),
      ),
      child: const Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.swap_horiz_rounded,
                size: 16,
                color: AppColors.royalBlue,
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Unit Converter with Navigation',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.navyBlue,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Text(
            'Precision Math Engine  •  v1.0',
            style: TextStyle(
              color: AppColors.darkGrey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientBackdropPainter extends CustomPainter {
  const _AmbientBackdropPainter({required this.drift});

  final double drift;

  @override
  void paint(Canvas canvas, Size size) {
    final topRightPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.skyBlue.withValues(alpha: 0.22),
          AppColors.skyBlue.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.92 + drift, size.height * 0.08),
          radius: size.width * 0.35,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.92 + drift, size.height * 0.08),
      size.width * 0.35,
      topRightPaint,
    );

    final bottomLeftPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.royalBlue.withValues(alpha: 0.08),
          AppColors.royalBlue.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.08 - drift, size.height * 0.85),
          radius: size.width * 0.32,
        ),
      );
    canvas.drawCircle(
      Offset(size.width * 0.08 - drift, size.height * 0.85),
      size.width * 0.32,
      bottomLeftPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientBackdropPainter oldDelegate) {
    return oldDelegate.drift != drift;
  }
}
