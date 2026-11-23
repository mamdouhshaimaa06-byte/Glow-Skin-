import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈
import 'package:glow_skin/core/localization/app_strings.dart';

class HomeNavBar extends StatelessWidget {
  const HomeNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    (Icons.home_outlined, 'home'),
    (Icons.assignment_outlined, 'routine'),
    (Icons.show_chart, 'nav_progress'),
    (Icons.person_outline_rounded, 'nav_profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.homeGlass, // 👈
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.15), // 👈
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: i == currentIndex
                          ? AppColors
                                .bgPurpleSoft // 👈
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[i].$1,
                          size: 24,
                          color: i == currentIndex
                              ? AppColors
                                    .brandPurple // 👈
                              : AppColors.homeSlate, // 👈
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr(_items[i].$2),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: i == currentIndex
                                ? AppColors
                                      .brandPurple // 👈
                                : AppColors.homeSlate, // 👈
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
