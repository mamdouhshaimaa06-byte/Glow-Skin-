import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈

class HomeGlassPanel extends StatelessWidget {
  const HomeGlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 26,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.homeGlass, // 👈
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.homeGlassBorder), // 👈
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.12), // 👈
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
