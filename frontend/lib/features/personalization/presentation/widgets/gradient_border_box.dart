import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';

/// سطح أبيض بإطار متدرج، ولو [filled] بيبقى كله بتدرج الأزرار.
class GradientBorderBox extends StatelessWidget {
  const GradientBorderBox({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 22,
    this.filled = false,
    this.borderGradient = softBorder,
  });

  static const LinearGradient softBorder = LinearGradient(
    colors: [AppColors.homeLilac, AppColors.scanFrameBorder],
  );

  static const double _borderWidth = 1.2;

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final bool filled;
  final Gradient borderGradient;

  @override
  Widget build(BuildContext context) {
    final innerRadius = BorderRadius.circular(radius - _borderWidth);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: filled ? AppColors.primaryGradient : borderGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowPurple,
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(_borderWidth),
        child: Material(
          type: filled ? MaterialType.transparency : MaterialType.canvas,
          color: filled ? null : AppColors.surface,
          borderRadius: filled ? null : innerRadius,
          child: InkWell(borderRadius: innerRadius, onTap: onTap, child: child),
        ),
      ),
    );
  }
}
