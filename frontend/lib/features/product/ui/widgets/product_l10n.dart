import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:glow_skin/features/product/logic/models/product.dart';

extension ProductL10n on BuildContext {
  bool get _isAr => watch<LocaleProvider>().languageCode == 'ar';

  // ============ المنتج ============

  /// اسم المنتج — النسخة الكاملة
  String pProductName(Product product) {
    if (_isAr) return product.name;
    return product.nameEn ?? product.name;
  }

  /// اسم المنتج — النسخة اللي product_details_page بيستخدمها
  /// (بتاخد productType و name، بترجع الاسم حسب اللغة)
  String pName(String productType, String name) {
    // بما إن الـ productType مش بيأثر في الاسم، بنرجع الاسم زي ما هو
    return name;
  }

  /// وصف المنتج
  String pProductDesc(Product product) {
    if (_isAr) return product.description ?? '';
    return product.descriptionEn ?? product.description ?? '';
  }

  /// السعر
  String pPrice(double price) {
    final n = price.toStringAsFixed(0);
    if (!_isAr) return '\$$n';
    return tr('price_fmt').replaceAll('{n}', digits(n));
  }

  // ============ الخطوة ============

  /// label الخطوة (Cleanser / Treatment / Moisturizer / Protect)
  /// بيترجم حسب اللغة
  String pStepLabel(String productType, String label) {
    // mapping بين الـ label الإنجليزي والـ key في AppStrings
    final normalized = label.trim().toLowerCase();
    const keyMap = {
      // step names that come from the server
      'cleanse': 'step_cleanser',
      'treat': 'step_treatment',
      'moisturize': 'step_moisturizer',
      'cleanser': 'step_cleanser',
      'treatment': 'step_treatment',
      'moisturizer': 'step_moisturizer',
      'protect': 'step_protect',
      'toner': 'step_toner',
      'serum': 'step_serum',
      'cream': 'step_cream',
      'sunscreen': 'step_sunscreen',
      'eye cream': 'step_eye_cream',
      'exfoliator': 'step_exfoliator',
    };

    final key = keyMap[normalized];
    if (key != null) {
      final translated = tr(key);
      // لو الترجمة رجعت نفس الـ key (يعني مش موجود في AppStrings)، نرجع label الأصلي
      if (translated != key) return translated;
    }

    // fallback: نرجع الـ label زي ما هو
    return label;
  }

  // ============ المكونات ============

  String pIngredient(String nameAr, String nameEn) {
    return _isAr ? nameAr : nameEn;
  }

  String pIngredientDesc(String desc) {
    return desc;
  }
}
