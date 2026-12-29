import 'dart:typed_data';

import 'package:glow_skin/shared/config/app_config.dart';
import 'package:glow_skin/shared/network/api_client.dart';

/// AnalysisHistory module → Data layer: Upload & Analysis Service (:5002) — SD-09
class HistoryApi {
  HistoryApi._();

  static ApiClient get _c => ApiClient.instance;
  static String get _url => AppConfig.uploadUrl;

  /// النقط (درجة كل تحليل) + المشاكل في كل تحليل، من الأقدم للأحدث
  static Future<Map<String, dynamic>> getProgress({int days = 365}) async {
    final r = await _c.get('$_url/analyses/progress?days=$days');
    return r.toMap();
  }

  /// صفحة من السجل، الأحدث الأول (PERF: 20 بس في كل مرة)
  static Future<Map<String, dynamic>> getAnalyses({
    int page = 1,
    int perPage = 20,
  }) async {
    final r = await _c.get('$_url/analyses?page=$page&per_page=$perPage');
    return r.toMap();
  }

  /// صورة التحليل (السيرفر بيرجّعها لصاحبتها بس — SEC)
  static Future<Uint8List?> getPhotoBytes(int photoId) =>
      _c.getBytes('$_url/upload/$photoId');

  /// تحليل واحد (السيرفر بيتأكد إنه بتاع نفس المستخدمة — SEC)
  static Future<Map<String, dynamic>> getAnalysis(int id) async {
    final r = await _c.get('$_url/analyses/$id');
    return r.toMap();
  }
}
