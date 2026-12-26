import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/cleanser_bottle.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/cream_jar.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/serum_bottle.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/twinkle_star.dart';

class ProductShelfCard extends StatefulWidget {
  const ProductShelfCard({super.key});

  @override
  State<ProductShelfCard> createState() => _ProductShelfCardState();
}

class _ProductShelfCardState extends State<ProductShelfCard>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _float;

  late final Animation<double> _cleanser;
  late final Animation<double> _serum;
  late final Animation<double> _cream;
  late final Animation<double> _labels;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();

    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);

    Animation<double> iv(double b, double e) => CurvedAnimation(
      parent: _enter,
      curve: Interval(b, e, curve: Curves.easeOutCubic),
    );

    _cleanser = iv(0.0, 0.5);
    _serum = iv(0.2, 0.7);
    _cream = iv(0.4, 0.9);
    _labels = iv(0.5, 1.0);
  }

  @override
  void dispose() {
    _enter.dispose();
    _float.dispose();
    super.dispose();
  }

  Widget _enterItem(Animation<double> a, Widget child) {
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 350 / 285,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: AppColors.surface.withValues(alpha: 0.7), // 👈 من AppColors
            width: 1.5,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surface.withValues(alpha: 0.75), // 👈 من AppColors
              AppColors.bgPurpleSoft.withValues(alpha: 0.6), // 👈 من AppColors
              AppColors.bgPinkSoft.withValues(alpha: 0.6), // 👈 من AppColors
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.bgPurpleSoft.withValues(
                alpha: 0.5,
              ), // 👈 من AppColors
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            const Positioned(
              left: 22,
              top: 18,
              child: TwinkleStar(size: 22, phase: 0.0),
            ),
            const Positioned(
              right: 20,
              top: 34,
              child: TwinkleStar(size: 16, phase: 0.4),
            ),
            const Positioned(
              left: 14,
              top: 90,
              child: TwinkleStar(size: 8, phase: 0.7),
            ),
            const Positioned(
              right: 16,
              top: 96,
              child: TwinkleStar(size: 8, phase: 0.2),
            ),

            Positioned.fill(
              child: AnimatedBuilder(
                animation: _enter,
                builder: (context, _) {
                  final p = const Interval(
                    0.6,
                    1.0,
                    curve: Curves.easeOut,
                  ).transform(_enter.value);
                  return CustomPaint(painter: _DottedArcPainter(progress: p));
                },
              ),
            ),

            Positioned(
              left: 14,
              right: 14,
              bottom: 38,
              height: 14,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.surface, // 👈 من AppColors
                      AppColors.bgPurpleSoft, // 👈 من AppColors
                      AppColors.surface, // 👈 من AppColors
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentMauve.withValues(
                        alpha: 0.25,
                      ), // 👈 من AppColors
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 46,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _enterItem(_cleanser, const CleanserBottle()),
                  _enterItem(
                    _serum,
                    AnimatedBuilder(
                      animation: _float,
                      builder: (context, child) {
                        final t = Curves.easeInOut.transform(_float.value);
                        return Transform.translate(
                          offset: Offset(0, -5 * t),
                          child: child,
                        );
                      },
                      child: const SerumBottle(),
                    ),
                  ),
                  _enterItem(_cream, const CreamJar()),
                ],
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: FadeTransition(
                opacity: _labels,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ShelfLabel(context.tr('shelf_cleanse'), active: false),
                    _ShelfLabel(context.tr('shelf_treat'), active: true),
                    _ShelfLabel(context.tr('shelf_restore'), active: false),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DottedArcPainter extends CustomPainter {
  _DottedArcPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.62);
    final radius = size.width * 0.38;
    final path = Path()
      ..addArc(
        Rect.fromCircle(center: center, radius: radius),
        math.pi,
        math.pi,
      );

    final paint = Paint()
      ..color = AppColors.accentMauve
          .withValues(alpha: 0.35) // 👈 من AppColors
      ..style = PaintingStyle.fill;

    for (final m in path.computeMetrics()) {
      final end = m.length * progress;
      for (double d = 0; d < end; d += 8) {
        final pos = m.getTangentForOffset(d)!.position;
        canvas.drawCircle(pos, 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedArcPainter old) =>
      old.progress != progress;
}

class _ShelfLabel extends StatelessWidget {
  const _ShelfLabel(this.text, {required this.active});
  final String text;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Text(
      text,
      style: TextStyle(
        fontSize: isRtl ? 11 : 10,
        letterSpacing: isRtl ? 0 : 0.6,
        fontWeight: FontWeight.w700,
        color: active
            ? AppColors
                  .titleDark // 👈 من AppColors
            : AppColors.titleDark.withValues(alpha: 0.55), // 👈 من AppColors
      ),
    );
  }
}
