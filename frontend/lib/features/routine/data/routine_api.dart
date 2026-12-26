import 'package:glow_skin/shared/config/app_config.dart';
import 'package:glow_skin/shared/network/api_client.dart';

/// Routine module → Data layer: Routine Service (:5004) — SD-07, SD-08
class RoutineApi {
  RoutineApi._();

  static ApiClient get _c => ApiClient.instance;
  static String get _url => AppConfig.routineUrl;

  /// السيرفر بيبني الروتين من آخر تحليل محفوظ، فمش بنبعت نوع البشرة
  /// ولا المشاكل من التطبيق (SEC + Single source of truth)
  static Future<Map<String, dynamic>> generateRoutine() async {
    final r = await _c.post('$_url/routines/generate', body: {});
    return r.toMap();
  }

  static Future<Map<String, dynamic>> getRoutine({
    String period = 'morning',
  }) async {
    final r = await _c.get('$_url/routines/me?period=$period');
    return r.toMap();
  }

  static Future<Map<String, dynamic>> completeStep(
    int stepId, {
    bool completed = true,
  }) async {
    final r = await _c.patch(
      '$_url/routines/steps/$stepId/complete',
      body: {'completed': completed},
    );
    return r.toMap();
  }

  /// {"days": [{date, completed, total}], "streak": n} — FR-25
  static Future<Map<String, dynamic>> getProgress({int days = 7}) async {
    final r = await _c.get('$_url/routines/progress?days=$days');
    return r.toMap();
  }

  static Future<Map<String, dynamic>> saveRoutine() async {
    final r = await _c.post('$_url/routines/save');
    return r.toMap();
  }
}
