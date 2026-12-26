import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// الخلفية الموحدة لكل الصفحات (لون أساسي + توهج بنفسجي فوق يمين +
/// توهج وردي تحت شمال). كل الألوان من AppColors بس، مفيش أرقام هنا.
/// الأماكن ثابتة ومش بتتقلب في العربي، زي ما هي في Figma.
///
/// الاستخدام: لفّي الـ Scaffold كله وخلّيه شفاف:
///   AppBackground(child: Scaffold(backgroundColor: Colors.transparent, ...))
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child, this.glowRadius = 0.8});

  final Widget child;

  /// نصف قطر التوهج كنسبة من عرض الشاشة.
  final double glowRadius;

  RadialGradient _glow(Alignment center, Color color) => RadialGradient(
    center: center,
    radius: glowRadius,
    colors: [color, color.withValues(alpha: 0.45), color.withValues(alpha: 0)],
    stops: const [0, 0.5, 1],
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.bgBase),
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
