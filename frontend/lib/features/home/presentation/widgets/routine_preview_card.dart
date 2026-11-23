import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈
import 'home_glass_panel.dart';

class RoutinePreviewCard extends StatelessWidget {
  const RoutinePreviewCard({
    super.key,
    this.title = 'Morning routine',
    this.steps = 'Cleanse · Treat · Moisturize',
    this.icon = Icons.wb_sunny_outlined,
    this.onTap,
  });

  final String title;
  final String steps;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: HomeGlassPanel(
        radius: 22,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.bgPurpleSoft, // 👈
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                color: AppColors.brandPurple, // 👈
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.homeInk, // 👈
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    steps,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.homeSlate, // 👈
                    ),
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
