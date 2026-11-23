import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈

class RoutineWideCard extends StatelessWidget {
  const RoutineWideCard({
    super.key,
    required this.title,
    required this.stepsLabel,
    required this.done,
    required this.total,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.onTap,
  });

  final String title;
  final String stepsLabel;
  final int done;
  final int total;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final segments = total < 1 ? 1 : total;

    return Material(
      color: AppColors.homeGlass, // 👈
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 13, 14, 13),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.homeInk, // 👈
                          ),
                        ),
                        const Spacer(),
                        Text(
                          stepsLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.homeSlate, // 👈
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < segments; i++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: i == segments - 1 ? 0 : 10,
                              ),
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color: i < done
                                      ? null
                                      : AppColors.bgPurpleSoft, // 👈
                                  gradient: i < done
                                      ? AppColors
                                            .primaryGradient // 👈
                                      : null,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                size: 20,
                color: AppColors.homeSlate, // 👈
              ),
            ],
          ),
        ),
      ),
    );
  }
}
