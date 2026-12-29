import 'package:glow_skin/features/auth/data/auth_api.dart';
import 'package:glow_skin/features/auth/external/google_sign_in_client.dart';

/// Auth module → Logic layer (SD-02 .. SD-05).
/// الشاشات بتكلم الـ controller ده بس، وهو اللي بيكلم AuthApi و GoogleSignInClient.
/// كل الدوال بترجّع: {'success', 'data' | 'error', 'errorType', 'code'}
class AuthController {
  AuthController._();

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required DateTime birthdate,
    required String gender,
    required bool acceptedPrivacyPolicy,
  }) => AuthApi.register(
    username: name.trim(),
    email: email.trim().toLowerCase(),
    password: password,
    // السيرفر عايز التاريخ بصيغة YYYY-MM-DD
    birthdate:
        '${birthdate.year.toString().padLeft(4, '0')}-'
        '${birthdate.month.toString().padLeft(2, '0')}-'
        '${birthdate.day.toString().padLeft(2, '0')}',
    gender: gender,
    acceptedPrivacyPolicy: acceptedPrivacyPolicy,
  );

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) => AuthApi.login(email: email.trim().toLowerCase(), password: password);

  static Future<Map<String, dynamic>> verifyEmail({
    required String email,
    required String code,
  }) =>
      AuthApi.verifyEmail(email: email.trim().toLowerCase(), code: code.trim());

  static Future<Map<String, dynamic>> resendCode({
    required String email,
    String purpose = 'verify_email',
  }) => AuthApi.resendCode(email: email.trim().toLowerCase(), purpose: purpose);

  static Future<Map<String, dynamic>> forgotPassword(String email) =>
      AuthApi.forgotPassword(email.trim().toLowerCase());

  static Future<Map<String, dynamic>> verifyResetCode({
    required String email,
    required String code,
  }) => AuthApi.verifyResetCode(
    email: email.trim().toLowerCase(),
    code: code.trim(),
  );

  static Future<Map<String, dynamic>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) => AuthApi.resetPassword(resetToken: resetToken, newPassword: newPassword);

  /// SD-04: Google → ID token → السيرفر يتأكد منه.
  /// [onTokenReady] بيتنادى بعد ما المستخدمة تختار الحساب (عشان الشاشة تعرض loading).
  static Future<Map<String, dynamic>> googleSignIn({
    void Function()? onTokenReady,
  }) async {
    final google = await GoogleSignInClient.getIdToken();
    if (google.cancelled) return {'success': false, 'cancelled': true};
    if (google.idToken == null) {
      return {'success': false, 'error': google.error};
    }
    onTokenReady?.call();
    return AuthApi.googleLogin(google.idToken!);
  }

  static Future<void> logout() => AuthApi.logout();

  /// الاسم المحفوظ على الموبايل وقت الدخول (من غير طلب للسيرفر)
  static Future<String> savedName() async =>
      (await AuthApi.getUsername()) ?? '';
}
