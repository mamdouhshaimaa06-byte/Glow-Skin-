import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/features/skin_scan/logic/models/skin_analysis_result.dart';

/// Figma (07 نتيجة بشرتك): "المشاكل المكتشفة" — أعلى ٣ مشاكل.
/// كل صف: صورة المشكلة + الاسم + مكانها في الوش + المستوى (كلمة + ٣ شرط).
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

extension ConcernLevelStyle on ConcernLevel {
  String get labelKey => switch (this) {
    ConcernLevel.high => 'sev_high',
    ConcernLevel.medium => 'sev_medium',
    ConcernLevel.low => 'sev_low',
  };

  /// كام شرطة متلونة من التلاتة
  int get bars => switch (this) {
    ConcernLevel.high => 3,
    ConcernLevel.medium => 2,
    ConcernLevel.low => 1,
  };

  /// لون الشرط والعلامات اللي على الصورة
  Color get color => switch (this) {
    ConcernLevel.high => AppColors.sevHigh,
    ConcernLevel.medium => AppColors.sevMedium,
    ConcernLevel.low => AppColors.sevLow,
  };

  /// لون الكلمة (أغمق شوية)
  Color get textColor => switch (this) {
    ConcernLevel.high => AppColors.sevHighText,
    ConcernLevel.medium => AppColors.sevMediumText,
    ConcernLevel.low => AppColors.sevLowText,
  };
}

/// اسم المشكلة كمفتاح موحد (acne, blackheads, dark_spots, ...)
String concernKey(String name) {
  final v = name.trim().toLowerCase().replaceAll(' ', '_');
  return v == 'darkspots' ? 'dark_spots' : v;
}

/// صورة المشكلة (نفس رسومات شاشة التحليل) — بتستخدمها صفحة التقدم كمان
String? concernAsset(String key) => switch (key) {
  'acne' => 'assets/images/analysis_acne.png',
  'blackheads' => 'assets/images/analysis_blackheads.png',
  'dark_spots' => 'assets/images/analysis_dark_spots.png',
  'wrinkles' => 'assets/images/analysis_wrinkles.png',
  'pores' => 'assets/images/analysis_pores.png',
  _ => null,
};

String _concernLabel(BuildContext context, String key, String raw) {
  const known = {
    'acne',
    'blackheads',
    'dark_spots',
    'wrinkles',
    'pores',
    'redness',
    'dryness',
    'oiliness',
    'sensitivity',
    'uneven_texture',
    'dullness',
  };
  if (known.contains(key)) return context.tr(key);
  return raw
      .split('_')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

class ConcernsCard extends StatelessWidget {
  const ConcernsCard({super.key, this.concerns = const [], this.max = 3});

  final List<SkinConcern> concerns;
  final int max;

  @override
  Widget build(BuildContext context) {
    final items = concerns.take(max).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 6),
          child: Text(
            context.tr('detected_concerns'),
            style: const TextStyle(
              color: AppColors.titleDark,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: Text(
              context.tr('no_concerns_found'),
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.subtitleGrey,
              ),
            ),
          ),
        for (int i = 0; i < items.length; i++) ...[
          _ConcernRow(concern: items[i]),
          if (i != items.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ConcernRow extends StatelessWidget {
  const _ConcernRow({required this.concern});
  final SkinConcern concern;

  @override
  Widget build(BuildContext context) {
    final level = levelOf(concern);
    final key = concernKey(concern.name);
    final asset = concernAsset(key);
    final zoneKey = 'zone_$key';
    final zone = context.tr(zoneKey);

    return SizedBox(
      height: 44,
      child: Row(
        children: [
          // ───── صورة المشكلة ─────
          ClipOval(
            child: asset != null
                ? Image.asset(asset, width: 44, height: 44, fit: BoxFit.cover)
                : Container(
                    width: 44,
                    height: 44,
                    color: AppColors.chipSelectedBg,
                    child: const Icon(
                      Icons.face_retouching_natural,
                      size: 22,
                      color: AppColors.accentViolet,
                    ),
                  ),
          ),
          const SizedBox(width: 12),

          // ───── الاسم + المكان ─────
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _concernLabel(context, key, concern.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.titleDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                // لو مفيش نص للمكان (مشكلة مش معروفة) ما نعرضش حاجة
                if (zone != zoneKey)
                  Text(
                    zone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.subtitleGrey,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // ───── المستوى ─────
          _SeverityMeter(level: level),
        ],
      ),
    );
  }
}

/// كلمة المستوى وتحتها ٣ شرط، المتلون منهم بيبدأ من ناحية البداية
class _SeverityMeter extends StatelessWidget {
  const _SeverityMeter({required this.level});
  final ConcernLevel level;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              context.tr(level.labelKey),
              style: TextStyle(
                color: level.textColor,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (int i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < level.bars
                          ? level.color
                          : AppColors.scanStepPending,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
