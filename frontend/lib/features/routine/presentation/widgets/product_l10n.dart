import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/localization/locale_provider.dart';

const _stepKeys = {
  'cleanser': 'p_step_cleanse',
  'serum': 'p_step_treat',
  'cream': 'p_step_moisturize',
};
const _nameKeys = {
  'cleanser': 'p_cleanser_name',
  'serum': 'p_serum_name',
  'cream': 'p_cream_name',
};
const _descKeys = {
  'cleanser': 'p_cleanser_desc',
  'serum': 'p_serum_desc',
  'cream': 'p_cream_desc',
};

// أسماء المكونات (أي اسم مش هنا بيفضل زي ما هو)
const _ingredientAr = {
  'salicylic acid': 'حمض الساليسيليك',
  'niacinamide': 'النياسيناميد',
  'hyaluronic acid': 'حمض الهيالورونيك',
  'glycerin': 'الجلسرين',
  'ceramides': 'السيراميد',
  'ceramide': 'السيراميد',
  'panthenol': 'البانثينول',
  'zinc': 'الزنك',
  'aloe vera': 'الألوفيرا',
  'vitamin c': 'فيتامين سي',
  'vitamin e': 'فيتامين إي',
  'retinol': 'الريتينول',
  'tea tree': 'شجرة الشاي',
  'squalane': 'السكوالين',
  'shea butter': 'زبدة الشيا',
  'green tea': 'الشاي الأخضر',
  'allantoin': 'الألانتوين',
  'centella': 'السنتيلا',
};

// وصف المكونات (بنطابق على النص الإنجليزي بالظبط)
const _ingredientDescAr = {
  'Clears excess oil and blackheads': 'يزيل الزيوت الزائدة والرؤوس السوداء',
  'Refines pores and evens texture': 'يصغّر المسام ويوحّد ملمس البشرة',
  'Keeps skin hydrated': 'يحافظ على ترطيب البشرة',
  'Balances oil and refines pores': 'يوازن الزيوت ويصغّر المسام',
  'Clears pores and reduces breakouts': 'ينظّف المسام ويقلل الحبوب',
  'Helps control shine and calm skin':
      'يساعد على التحكم في اللمعان وتهدئة البشرة',
  'Attracts moisture to keep skin plump':
      'يجذب الرطوبة للحفاظ على امتلاء البشرة',
  'Restores the skin barrier': 'يعيد بناء حاجز البشرة',
  'Deep hydration for dry skin': 'ترطيب عميق للبشرة الجافة',
  'Lightweight, non-greasy moisture': 'ترطيب خفيف غير دهني',
};

/// ترجمة بيانات المنتج في العربي فقط. في الإنجليزي بيرجّع النص الأصلي.
extension ProductL10n on BuildContext {
  bool get _isAr => watch<LocaleProvider>().languageCode == 'ar';

  String _byType(Map<String, String> keys, String type, String fallback) {
    if (!_isAr) return fallback;
    final k = keys[type];
    return k == null ? fallback : tr(k);
  }

  String pStepLabel(String type, String fallback) =>
      _byType(_stepKeys, type, fallback);

  String pName(String type, String fallback) =>
      _byType(_nameKeys, type, fallback);

  String pDesc(String type, String fallback) =>
      _byType(_descKeys, type, fallback);

  String pPrice(double price) {
    final n = price.toStringAsFixed(0);
    if (!_isAr) return '\$$n';
    return tr('price_fmt').replaceAll('{n}', digits(n));
  }

  String pIngredient(String name) {
    if (!_isAr) return name;
    final lower = name.trim().toLowerCase();
    for (final e in _ingredientAr.entries) {
      if (lower.startsWith(e.key)) {
        return e.value + name.trim().substring(e.key.length);
      }
    }
    return name;
  }

  String pIngredientDesc(String desc) {
    if (!_isAr) return desc;
    return _ingredientDescAr[desc.trim()] ?? desc;
  }
}
