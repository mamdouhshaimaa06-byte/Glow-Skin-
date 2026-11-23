import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈
import 'glass_card.dart';

class SkinTypeCard extends StatelessWidget {
  const SkinTypeCard({
    super.key,
    required this.skinType,
    required this.match,
    this.avatar,
  });
  final String skinType;
  final int match;
  final ImageProvider? avatar;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(2.5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient, // 👈
            ),
            child: CircleAvatar(
              backgroundColor: AppColors.scanBgSoft, // 👈
              backgroundImage: avatar,
              child: avatar == null
                  ? const Icon(
                      Icons.person_rounded,
                      color: AppColors.scanOrchid, // 👈
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Skin type',
                  style: TextStyle(
                    color: AppColors.hint, // 👈
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  skinType,
                  style: const TextStyle(
                    color: AppColors.scanInk, // 👈
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.brandPurple.withValues(alpha: 0.12), // 👈
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$match% match',
              style: const TextStyle(
                color: AppColors.brandPurple, // 👈
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
