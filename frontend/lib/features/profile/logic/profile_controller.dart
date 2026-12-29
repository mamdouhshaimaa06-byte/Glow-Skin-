import 'package:glow_skin/features/auth/logic/auth_controller.dart';
import 'package:glow_skin/features/product/data/product_api.dart';
import 'package:glow_skin/features/profile/data/profile_api.dart';
import 'package:glow_skin/features/profile/logic/models/user_profile.dart';
import 'package:glow_skin/features/routine/data/routine_api.dart';
import 'package:glow_skin/features/skin_scan/data/scan_api.dart';

/// Profile module → Logic layer (SD-12, SD-13, SD-14).
/// Profile بيستخدم Auth و SkinScan و Routine و Product (زي الـ Uses diagram).
class ProfileController {
  ProfileController._();

  /// SD-12: البروفايل + آخر تحليل + الـ streak + عدد المفضلة، الأربعة في نفس الوقت (PERF)
  /// null لو البروفايل نفسه ما رجعش
  static Future<AccountSummary?> loadAccount({String lang = 'ar'}) async {
    final r = await Future.wait([
      ProfileApi.getProfile(),
      ScanApi.latestAnalysis(),
      RoutineApi.getProgress(days: 30),
      ProductApi.getFavorites(lang: lang),
    ]);
    final profile = r[0];
    if (profile['success'] != true) return null;

    final latest = r[1]['success'] == true
        ? r[1]['data'] as Map<String, dynamic>?
        : null;
    final progress = r[2]['success'] == true
        ? r[2]['data'] as Map<String, dynamic>?
        : null;
    final favorites = r[3]['success'] == true ? r[3]['data'] as List? : null;

    return AccountSummary(
      profile: UserProfile.fromJson(profile['data'] as Map<String, dynamic>),
      skinType: latest?['skinType']?.toString(),
      lastScore: latest?['skinScore'] as int?,
      lastAnalysisDate: DateTime.tryParse(
        latest?['createdAt']?.toString() ?? '',
      )?.toLocal(),
      concernsCount: (latest?['concernNames'] as List?)?.length,
      streak: (progress?['streak'] ?? 0) as int,
      favoritesCount: favorites?.length ?? 0,
    );
  }

  /// SD-12: الحقول المسموحة بس، والسيرفر بيتأكد تاني (SEC)
  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required List<String> skinGoals,
    required List<String> currentProducts,
  }) => ProfileApi.updateProfile({
    'name': name.trim(),
    'skin_goals': skinGoals,
    'current_products': currentProducts
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList(),
  });

  /// SD-13
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => ProfileApi.changePassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );

  /// SD-14: لو نجح بنمسح الـ token من الموبايل كمان
  static Future<Map<String, dynamic>> deleteAccount({String? password}) async {
    final r = await ProfileApi.deleteAccount(password: password);
    if (r['success'] == true) await AuthController.logout();
    return r;
  }

  static Future<void> logout() => AuthController.logout();
}
