import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

import 'package:glow_skin/features/profile/ui/quick_questions/widgets/gradient_border_box.dart';

class AllergyChip extends StatelessWidget {
  const AllergyChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GradientBorderBox(
        radius: 24,
        filled: selected,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 13.5,
              color: selected ? AppColors.surface : AppColors.titleDark,
            ),
          ),
        ),
      ),
    );
  }
}
