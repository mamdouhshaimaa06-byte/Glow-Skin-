import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈

class RoutineMiniCard extends StatelessWidget {
  const RoutineMiniCard({
    super.key,
    required this.title,
    required this.done,
    required this.total,
    this.onTap,
  });

  final String title;
  final int done;
  final int total;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;

    return Material(
      color: AppColors.homeGlass, // 👈
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.homeInk, // 👈
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$done/$total done',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.homeSlate, // 👈
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 6,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: AppColors.bgPurpleSoft, // 👈
                  borderRadius: BorderRadius.circular(6),
                ),
                child: FractionallySizedBox(
                  widthFactor: progress.clamp(0.04, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient, // 👈
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
