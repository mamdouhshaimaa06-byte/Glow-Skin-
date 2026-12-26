import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

import 'package:glow_skin/features/profile/ui/quick_questions/widgets/gradient_border_box.dart';

/// كارت اختيار: عنوان + وصف اختياري + دايرة الاختيار.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
      child: Semantics(
        button: true,
        selected: selected,
        child: GradientBorderBox(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: subtitle == null ? 64 : 74),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                            height: 1.5,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              height: 1.4,
                              color: AppColors.homeSlate,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _RadioMark(selected: selected),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: Container(
        key: ValueKey(selected),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: selected ? AppColors.primaryGradient : null,
          border: selected
              ? null
              : Border.all(color: AppColors.scanHighBar, width: 2),
        ),
        child: selected
            ? const Icon(Icons.check_rounded, color: AppColors.surface, size: 18)
            : null,
      ),
    );
  }
}
