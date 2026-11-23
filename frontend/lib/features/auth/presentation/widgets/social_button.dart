import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';

class SocialButton extends StatelessWidget {
  final String label;
  final Widget? leading;
  final VoidCallback onTap;

  const SocialButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface, // 👈 من AppColors
          side: BorderSide(
            color: AppColors.mutedLilac.withValues(alpha: 0.5),
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 10)],
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.titleDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
