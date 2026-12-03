import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import '../../domain/entities/skin_analysis_result.dart';

enum ConcernLevel { high, medium, low }

ConcernLevel levelFromPercent(int percent) {
  if (percent >= 60) return ConcernLevel.high;
  if (percent >= 30) return ConcernLevel.medium;
  return ConcernLevel.low;
}

class ConcernItem {
  const ConcernItem(this.name, this.level, {this.percent});

  final String name; // 👈 خام (snake_case) — ده اللي بيتعرض في _concernLabel
  final ConcernLevel level;
  final int? percent;

  factory ConcernItem.fromConcern(SkinConcern c) =>
      ConcernItem(c.name, levelFromPercent(c.percent), percent: c.percent);

  double get barValue =>
      percent != null ? (percent! / 100).clamp(0.04, 1.0) : level.defaultValue;
}

extension on ConcernLevel {
  String get labelKey => switch (this) {
    ConcernLevel.high => 'high',
    ConcernLevel.medium => 'medium',
    ConcernLevel.low => 'low',
  };

  Color get textColor => switch (this) {
    ConcernLevel.high => AppColors.brandPurple,
    ConcernLevel.medium => AppColors.brandPink,
    ConcernLevel.low => AppColors.scanLowBar,
  };

  Color get barColor => switch (this) {
    ConcernLevel.high => AppColors.scanHighBar,
    ConcernLevel.medium => AppColors.brandPink,
    ConcernLevel.low => AppColors.scanLowBar,
  };

  double get defaultValue => switch (this) {
    ConcernLevel.high => 0.88,
    ConcernLevel.medium => 0.55,
    ConcernLevel.low => 0.20,
  };
}

// 👇 ضفنا mapping لأسماء الـ AI (wrinkles, pores, ... إلخ)
String _concernLabel(BuildContext context, String name) {
  const keys = {
    // existing
    'acne': 'acne',
    'blackheads': 'blackheads',
    'dark spots': 'dark_spots',
    'dark_spots': 'dark_spots',
    'darkspots': 'dark_spots',
    // 👇 ضيفي الـ keys دي في AppStrings (أو استخدمي fallback)
    'wrinkles': 'wrinkles',
    'pores': 'pores',
    'redness': 'redness',
    'dryness': 'dryness',
    'oiliness': 'oiliness',
    'sensitivity': 'sensitivity',
    'uneven_texture': 'uneven_texture',
    'dullness': 'dullness',
  };
  final k = keys[name.trim().toLowerCase()];
  if (k == null) {
    // 👇 fallback: نعمل pretty name من الاسم الخام
    return name
        .split('_')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
  return context.tr(k);
}

class ConcernsCard extends StatelessWidget {
  const ConcernsCard({super.key, this.concerns = const []});

  final List<SkinConcern> concerns;

  static const List<ConcernItem> demoItems = [
    ConcernItem('Acne', ConcernLevel.high),
    ConcernItem('Blackheads', ConcernLevel.medium),
    ConcernItem('Dark Spots', ConcernLevel.low),
  ];

  @override
  Widget build(BuildContext context) {
    final items = concerns.isEmpty
        ? demoItems
        : concerns.map(ConcernItem.fromConcern).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('detected_concerns'),
                style: const TextStyle(
                  color: AppColors.scanInk,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                context
                    .tr('concerns_found')
                    .replaceAll('{n}', '${items.length}'),
                style: const TextStyle(
                  color: AppColors.brandPurple,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          for (int i = 0; i < items.length; i++) ...[
            _ConcernRow(item: items[i]),
            if (i != items.length - 1) const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _ConcernRow extends StatelessWidget {
  const _ConcernRow({required this.item});
  final ConcernItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _concernLabel(context, item.name), // 👈 بيعمل lookup أو fallback
              style: const TextStyle(
                color: AppColors.scanInk,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              context.tr(item.level.labelKey),
              style: TextStyle(
                color: item.level.textColor,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Bar(value: item.barValue, color: item.level.barColor),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.value, required this.color});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const h = 8.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(h),
          child: Stack(
            children: [
              Container(height: h, color: AppColors.scanBarTrack),
              FractionallySizedBox(
                widthFactor: v.clamp(0.0, 1.0),
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  height: h,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(h),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
