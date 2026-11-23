import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈
import 'round_icon_button.dart';

class ResultsTopBar extends StatelessWidget {
  const ResultsTopBar({
    super.key,
    required this.scannedAt,
    required this.onBack,
    this.onShare,
  });
  final String scannedAt;
  final VoidCallback onBack;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        RoundIconButton(icon: Icons.arrow_back_ios_new_rounded, onTap: onBack),
        Expanded(
          child: Column(
            children: [
              const Text(
                'Your results',
                style: TextStyle(
                  color: AppColors.scanInk, // 👈
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                scannedAt,
                style: const TextStyle(
                  color: AppColors.hint, // 👈
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        RoundIconButton(
          icon: Icons.ios_share_rounded,
          onTap: onShare ?? () {},
          color: AppColors.brandPurple, // 👈
        ),
      ],
    );
  }
}
