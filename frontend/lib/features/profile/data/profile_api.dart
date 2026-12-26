import 'package:glow_skin/shared/config/app_config.dart';
import 'package:glow_skin/shared/network/api_client.dart';

/// Profile module → Data layer: البروفايل في Auth Service (:5001) — SD-12
class ProfileApi {
  ProfileApi._();

  static ApiClient get _c => ApiClient.instance;
  static String get _url => AppConfig.authUrl;

  static Future<Map<String, dynamic>> getProfile() async {
    final r = await _c.get('$_url/auth/me');
    return r.toMap();
  }

  /// PATCH /auth/me — السيرفر بيقبل: name, birthdate, gender, skin_goals, current_products بس (SEC)
  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> changes) async {
    final r = await _c.patch('$_url/auth/me', body: changes);
    return r.toMap();
  }

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final r = await _c.post(
      '$_url/auth/change-password',
      body: {'current_password': currentPassword, 'new_password': newPassword},
    );
    return r.toMap();
  }

  /// SD-14: السيرفر بيمسح الداتا من كل الـ services الأول، وبعدين الحساب.
  /// حساب بباسورد لازم يبعت الباسورد، وحساب Google ما يبعتش حاجة.
  static Future<Map<String, dynamic>> deleteAccount({String? password}) async {
    final r = await _c.delete(
      '$_url/auth/me',
      body: password == null ? null : {'password': password},
    );
    return r.toMap();
  }
}
