import 'package:shared_preferences/shared_preferences.dart';

/// Preferences module → External layer:
/// حاجات محفوظة على الموبايل بس، من غير سيرفر — SD-01
class SharedPreferencesClient {
  SharedPreferencesClient._();

  static Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
  }

  static Future<bool> hasSeenOnboarding() async =>
      (await SharedPreferences.getInstance()).getBool('has_seen_onboarding') ??
      false;

  static Future<void> setQuestionsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_questions', true);
  }

  static Future<bool> hasSeenQuestions() async =>
      (await SharedPreferences.getInstance()).getBool('has_seen_questions') ??
      false;
}
