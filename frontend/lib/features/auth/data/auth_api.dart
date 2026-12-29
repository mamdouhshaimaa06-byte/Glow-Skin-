import 'package:shared_preferences/shared_preferences.dart';
import 'package:glow_skin/shared/config/app_config.dart';
import 'package:glow_skin/shared/network/api_client.dart';

/// Auth module → Data layer: كل طلبات Auth Service (:5001) — SD-02 .. SD-05
class AuthApi {
  AuthApi._();

  static ApiClient get _c => ApiClient.instance;
  static String get _url => AppConfig.authUrl;

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String birthdate, // YYYY-MM-DD
    required String gender, // 'female' | 'male'
    required bool acceptedPrivacyPolicy,
  }) async {
    final r = await _c.post(
      '$_url/auth/register',
      auth: false,
      body: {
        'name': username,
        'email': email,
        'password': password,
        'birthdate': birthdate,
        'gender': gender,
        'accepted_privacy_policy': acceptedPrivacyPolicy,
      },
    );
    return r.toMap();
  }

  static Future<Map<String, dynamic>> verifyEmail({
    required String email,
    required String code,
  }) async {
    final r = await _c.post(
      '$_url/auth/verify-email',
      auth: false,
      body: {'email': email, 'code': code},
    );
    if (r.ok) await _signedIn(r.data);
    return r.toMap();
  }

  /// code = email_not_verified لو 403
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final r = await _c.post(
      '$_url/auth/login',
      auth: false,
      body: {'email': email, 'password': password},
    );
    if (r.ok) await _signedIn(r.data);
    return r.toMap();
  }

  static Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final r = await _c.post(
      '$_url/auth/google',
      auth: false,
      body: {'id_token': idToken},
    );
    if (!r.ok) return r.toMap();
    await _signedIn(r.data);
    return {...r.toMap(), 'is_new_user': r.data['is_new_user'] == true};
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final r = await _c.post(
      '$_url/auth/forgot-password',
      auth: false,
      body: {'email': email},
    );
    return r.toMap();
  }

  /// بيرجّع reset_token
  static Future<Map<String, dynamic>> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final r = await _c.post(
      '$_url/auth/verify-reset-code',
      auth: false,
      body: {'email': email, 'code': code},
    );
    return r.toMap();
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    final r = await _c.post(
      '$_url/auth/reset-password',
      auth: false,
      body: {'reset_token': resetToken, 'new_password': newPassword},
    );
    return r.toMap();
  }

  static Future<Map<String, dynamic>> resendCode({
    required String email,
    String purpose = 'verify_email',
  }) async {
    final r = await _c.post(
      '$_url/auth/resend-code',
      auth: false,
      body: {'email': email, 'purpose': purpose},
    );
    final map = r.toMap();
    if (!r.ok && r.data is Map) map['retry_after'] = r.data['retry_after'];
    return map;
  }

  /// بيمسح الـ token وبيانات المستخدمة من الموبايل (SEC)
  static Future<void> logout() async {
    await _c.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('username');
    await prefs.remove('user_email');
  }

  static Future<bool> isLoggedIn() async => (await _c.token) != null;

  static Future<String?> getUsername() async =>
      (await SharedPreferences.getInstance()).getString('username');

  /// بعد أي دخول ناجح: نحفظ الـ token وبيانات المستخدمة الأساسية
  static Future<void> _signedIn(dynamic data) async {
    final token = data is Map ? data['access_token'] as String? : null;
    if (token == null) return;
    await _c.saveToken(token);

    final me = await _c.get('$_url/auth/me');
    if (me.ok && me.data is Map) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', me.data['id'] ?? 0);
      await prefs.setString('username', me.data['name'] ?? '');
      await prefs.setString('user_email', me.data['email'] ?? '');
    }
  }
}
