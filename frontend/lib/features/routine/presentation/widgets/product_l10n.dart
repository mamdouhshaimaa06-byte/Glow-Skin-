import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/localization/locale_provider.dart';
import '../../domain/entities/product.dart';

extension ProductL10n on BuildContext {
  bool get _isAr => watch<LocaleProvider>().languageCode == 'ar';

  String pProductName(Product product) {
    if (_isAr) return product.name;
    return product.nameEn ?? product.name;
  }

  String pProductDesc(Product product) {
    if (_isAr) return product.description ?? '';
    return product.descriptionEn ?? product.description ?? '';
  }

  String pPrice(double price) {
    final n = price.toStringAsFixed(0);
    if (!_isAr) return '\$$n';
    return tr('price_fmt').replaceAll('{n}', digits(n));
  }

  String pIngredient(String nameAr, String nameEn) {
    return _isAr ? nameAr : nameEn;
  }

  String pIngredientDesc(String desc) {
    return desc;
  }
}
