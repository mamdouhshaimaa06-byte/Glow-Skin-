import 'package:glow_skin/features/preferences/external/shared_preferences_client.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/network/api_client.dart';

/// Preferences module → Logic layer (SD-01):
/// بيقرر أول شاشة بعد الـ Splash، من الموبايل بس ومن غير أي طلب للسيرفر (PERF).
///   أول مرة            → Onboarding
///   فيه token محفوظ    → Home
///   غير كده            → Login
/// لو الـ token منتهي، أول طلب هيرجّع 401 والـ ApiClient هيرجّعها Login (SEC).
class StartupNavigator {
  StartupNavigator._();

  static Future<String> firstRoute() async {
    if (!await SharedPreferencesClient.hasSeenOnboarding()) {
      return AppRoutes.onboarding;
    }
    final token = await ApiClient.instance.token;
    return token != null ? AppRoutes.home : AppRoutes.login;
  }

  /// المستخدمة خلّصت (أو تخطّت) الـ Onboarding
  static Future<void> finishOnboarding() =>
      SharedPreferencesClient.setOnboardingSeen();
}
