import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// تنسيق التواريخ والنصوص بلغة التطبيق (جوه build بس)
extension HistoryFormat on BuildContext {
  String monthName(DateTime d) => tr('month_${d.month}');

  /// 12 ديسمبر 2026
  String fullDate(DateTime d) =>
      '${digits(d.day)} ${monthName(d)} ${digits(d.year)}';

  /// "زادت 4 نقاط" / "قلّت 3 نقاط" / "زي ما هي"
  String changeText(int change) {
    if (change == 0) return tr('points_same');
    final key = change > 0 ? 'points_up' : 'points_down';
    return tr(key).replaceAll('{n}', digits(change.abs()));
  }

  /// "مشكلتان ظاهرتان" ...
  String visibleConcerns(int n) {
    if (n == 0) return tr('concerns_visible_0');
    if (n == 1) return tr('concerns_visible_1');
    if (n == 2) return tr('concerns_visible_2');
    return tr('concerns_visible_n').replaceAll('{n}', digits(n));
  }

  /// اسم المشكلة بلغة التطبيق (acne → حب الشباب)
  String concernName(String key) {
    final t = tr(key);
    return t == key ? key.replaceAll('_', ' ') : t;
  }
}

/// لون التغيير: أخضر لو زادت، أحمر لو قلّت
/// لون التغيير: أخضر لو زادت، أحمر لو قلّت
Color changeColor(int change) => change > 0
    ? AppColors.changeUp
    : change < 0
    ? AppColors.changeDown
    : AppColors.hint;
