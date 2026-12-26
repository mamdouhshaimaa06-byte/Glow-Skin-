import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/features/skin_scan/logic/models/skin_analysis_result.dart';

/// Figma (نتيجة بشرتك): كارت "المشاكل المكتشفة" — أعلى ٣ مشاكل
/// كل واحدة: الاسم + chip المستوى + شريط. من غير نسب مئوية.
enum ConcernLevel { high, medium, low }

/// الـ severity جاية من السيرفر (scoring.py)، ولو مش موجودة نحسبها بنفس حدود السيرفر.
ConcernLevel levelOf(SkinConcern c) {
  switch (c.severity?.toLowerCase()) {
    case 'high':
      return ConcernLevel.high;
    case 'moderate':
    case 'medium':
      return ConcernLevel.medium;
    case 'mild':
    case 'low':
      return ConcernLevel.low;
  }
  if (c.percent >= 80) return ConcernLevel.high;
  if (c.percent >= 65) return ConcernLevel.medium;
  return ConcernLevel.low;
}

extension on ConcernLevel {
  String get labelKey => switch (this) {
        ConcernLevel.high => 'high',
        ConcernLevel.medium => 'medium',
        ConcernLevel.low => 'low',
      };

  Color get chipBg => switch (this) {
        ConcernLevel.high => const Color(0xFFFDE7EF),
        ConcernLevel.medium => const Color(0xFFFFF1E3),
        ConcernLevel.low => const Color(0xFFE6F7F1),
      };

  Color get color => switch (this) {
        ConcernLevel.high => const Color(0xFFF0508A),
        ConcernLevel.medium => const Color(0xFFF0912E),
        ConcernLevel.low => const Color(0xFF17A884),
      };
}

String _concernLabel(BuildContext context, String name) {
  const keys = {
    'acne': 'acne',
    'blackheads': 'blackheads',
    'dark spots': 'dark_spots',
    'dark_spots': 'dark_spots',
    'darkspots': 'dark_spots',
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
    return name
        .split('_')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
  return context.tr(k);
}

class ConcernsCard extends StatelessWidget {
  const ConcernsCard({super.key, this.concerns = const [], this.max = 3});

  final List<SkinConcern> concerns;
  final int max;

  @override
  Widget build(BuildContext context) {
    final items = concerns.take(max).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B2E83).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('detected_concerns'),
                  style: const TextStyle(
                    color: Color(0xFF1E1B3A),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE4FD),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  context.digits(items.length),
                  style: const TextStyle(
                    color: Color(0xFF8B4CEF),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            Text(
              context.tr('no_concerns_found'),
              style: const TextStyle(fontSize: 14, color: Color(0xFF5F5975)),
            ),
          for (int i = 0; i < items.length; i++) ...[
            _ConcernRow(concern: items[i]),
            if (i != items.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _ConcernRow extends StatelessWidget {
  const _ConcernRow({required this.concern});
  final SkinConcern concern;

  @override
  Widget build(BuildContext context) {
    final level = levelOf(concern);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _concernLabel(context, concern.name),
                style: const TextStyle(
                  color: Color(0xFF1E1B3A),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: level.chipBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                context.tr(level.labelKey),
                style: TextStyle(
                  color: level.color,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _Bar(value: (concern.percent / 100).clamp(0.05, 1.0), color: level.color),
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
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(h),
        child: Stack(
          children: [
            Container(height: h, color: const Color(0xFFF1EEF8)),
            FractionallySizedBox(
              widthFactor: v,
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
      ),
    );
  }
}
