import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  // اسم جديد عشان القيمة القديمة 'en' المحفوظة في الجهاز تتجاهل
  static const _key = 'app_language_v2';
  static const _defaultLang = 'ar'; // العربي هو الأساس

  Locale _locale = const Locale(_defaultLang);

  Locale get locale => _locale;

  String get languageCode => _locale.languageCode;

  bool get isArabic => languageCode == 'ar';

  Future<void> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString(_key) ?? _defaultLang;
    _locale = Locale(langCode);
    notifyListeners();
  }

  Future<void> changeLocale(String langCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, langCode);
    _locale = Locale(langCode);
    notifyListeners();
  }
}
