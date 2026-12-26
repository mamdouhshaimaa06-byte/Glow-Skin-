import 'dart:io';

import 'package:glow_skin/features/skin_scan/data/scan_api.dart';
import 'package:glow_skin/features/skin_scan/logic/models/skin_analysis_result.dart';

/// نتيجة التحليل للشاشة: يا نتيجة، يا كود سبب الفشل
class ScanOutcome {
  const ScanOutcome.success(this.result) : errorCode = null, sessionExpired = false;
  const ScanOutcome.failure(this.errorCode) : result = null, sessionExpired = false;
  const ScanOutcome.sessionExpired() : result = null, errorCode = null, sessionExpired = true;

  final SkinAnalysisResult? result;

  /// no_face / blurry / too_dark ... (422) أو network / timeout / server
  final String? errorCode;

  /// 401: الـ ApiClient رجّع المستخدمة لـ Login بالفعل
  final bool sessionExpired;
}

/// SkinScan module → Logic layer (SD-06)
class SkinScanController {
  SkinScanController._();

  static Future<ScanOutcome> analyze(File photo) async {
    final r = await ScanApi.analyzeSkin(photo);
    if (r['success'] == true) {
      return ScanOutcome.success(
        SkinAnalysisResult.fromApiJson(r['data'] as Map<String, dynamic>),
      );
    }
    if (r['errorType'] == 'unauthorized') return const ScanOutcome.sessionExpired();
    return ScanOutcome.failure((r['code'] ?? 'unknown').toString());
  }
}
