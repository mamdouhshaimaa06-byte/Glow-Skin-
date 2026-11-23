import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈
import 'package:glow_skin/core/localization/app_strings.dart';
import 'home_glass_panel.dart';

class ScanTips extends StatelessWidget {
  const ScanTips({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('tips_title'),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.homeInk, // 👈
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _TipCard(
                icon: _TipIcon.sun,
                title: context.tr('tip_light'),
                subtitle: context.tr('tip_light_sub'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _TipCard(
                icon: _TipIcon.noMakeup,
                title: context.tr('tip_nomakeup'),
                subtitle: context.tr('tip_nomakeup_sub'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _TipCard(
                icon: _TipIcon.face,
                title: context.tr('tip_face'),
                subtitle: context.tr('tip_face_sub'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 16,
                color: AppColors.homeSlate, // 👈
              ),
              const SizedBox(width: 6),
              Text(
                context.tr('photos_private'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.homeSlate, // 👈
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _TipIcon { sun, noMakeup, face }

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final _TipIcon icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return HomeGlassPanel(
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _badge(),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.homeInk, // 👈
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: AppColors.homeSlate, // 👈
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge() {
    final isPink = icon == _TipIcon.noMakeup;

    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isPink
            ? AppColors
                  .bgPinkSoft // 👈
            : AppColors.bgPurpleSoft, // 👈
      ),
      child: switch (icon) {
        _TipIcon.sun => const Icon(
          Icons.wb_sunny_outlined,
          size: 16,
          color: AppColors.brandPurple, // 👈
        ),
        _TipIcon.noMakeup => const Icon(
          Icons.close_rounded,
          size: 16,
          color: AppColors.brandPink, // 👈
        ),
        _TipIcon.face => Container(
          width: 9,
          height: 13,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.brandPurple, width: 1.8), // 👈
          ),
        ),
      },
    );
  }
}
