import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart'; // 👈
import 'package:glow_skin/shared/localization/app_strings.dart';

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
      // Figma: ارتفاع 63، أبيض، حدود #ECE9F5، ظل خفيف
      height: 63,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.fieldBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B2E83).withValues(alpha: 0.06),
            blurRadius: 16,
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
                    width: 82,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      // Figma: الـ tab المختار pill بنفسجي والأيقونة والكلام أبيض
                      color: i == currentIndex
                          ? const Color(0xFF8D5DD7)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[i].$1,
                          size: 22,
                          color: i == currentIndex
                              ? Colors.white
                              : const Color(0xFF5F5975),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.tr(_items[i].$2),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: i == currentIndex
                                ? Colors.white
                                : const Color(0xFF5F5975),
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
