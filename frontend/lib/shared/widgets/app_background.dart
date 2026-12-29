import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// الخلفية الموحدة لكل الصفحات. كل الألوان من AppColors بس.
///   AppBackground(...)              → الـ UI الجديد: لون واحد فاتح (bgBase)
///   AppBackground(glow: true, ...)  → الـ Splash بس: اللون القديم + توهج
///                                     بنفسجي فوق يمين ووردي تحت شمال
///
/// الاستخدام: لفّي الـ Scaffold كله وخلّيه شفاف:
///   AppBackground(child: Scaffold(backgroundColor: Colors.transparent, ...))
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.glow = false,
    this.glowRadius = 0.8,
  });

  final Widget child;

  /// true = شكل الـ Splash القديم (لون + توهج)
  final bool glow;

  /// نصف قطر التوهج كنسبة من عرض الشاشة (مع glow بس).
  final double glowRadius;

  RadialGradient _glow(Alignment center, Color color) => RadialGradient(
    center: center,
    radius: glowRadius,
    colors: [color, color.withValues(alpha: 0.45), color.withValues(alpha: 0)],
    stops: const [0, 0.5, 1],
  );

  @override
  Widget build(BuildContext context) {
    if (!glow) {
      return Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: AppColors.bgBase),
          child,
        ],
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.splashBg),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _glow(Alignment.topRight, AppColors.bgGlowPurple),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _glow(Alignment.bottomLeft, AppColors.bgGlowPink),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
