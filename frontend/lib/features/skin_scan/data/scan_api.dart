import 'dart:io';

import 'package:glow_skin/shared/config/app_config.dart';
import 'package:glow_skin/shared/network/api_client.dart';

/// SkinScan module → Data layer: Upload & Analysis Service (:5002) — SD-06
class ScanApi {
  ScanApi._();

  static ApiClient get _c => ApiClient.instance;
  static String get _url => AppConfig.uploadUrl;

  /// فحص الجودة + الموديلين في طلب واحد (timeout 30 ثانية)
  /// code في حالة الفشل: no_face / blurry / too_dark ... أو network / timeout / server
  static Future<Map<String, dynamic>> analyzeSkin(File image) async {
    final r = await _c.upload(
      '$_url/upload/analyze',
      field: 'file',
      filePath: image.path,
      timeout: AppConfig.analyzeTimeout,
    );
    return r.toMap();
  }

  /// آخر تحليل للمستخدمة (لكروت الرئيسية والبروفايل)، data = null لو مفيش
  static Future<Map<String, dynamic>> latestAnalysis() async {
    final r = await _c.get('$_url/analyses?page=1&per_page=1');
    final map = r.toMap();
    if (r.ok) {
      final items = (r.data is Map ? r.data['items'] : null) as List?;
      map['data'] = (items == null || items.isEmpty) ? null : items.first;
    }
    return map;
  }

  static Future<Map<String, dynamic>> checkQuality(File image) async {
    final r = await _c.upload(
      '$_url/upload/check',
      field: 'file',
      filePath: image.path,
      timeout: AppConfig.requestTimeout,
    );
    return r.toMap();
  }
}
