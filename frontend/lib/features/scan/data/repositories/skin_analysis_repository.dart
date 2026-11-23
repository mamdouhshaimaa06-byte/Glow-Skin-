import '../../domain/entities/skin_analysis_result.dart';

class SkinAnalysisRepository {
  Future<SkinAnalysisResult> analyzeSkin() async {
    // 👈 هنا مستقبلاً هنبعت الصورة للـ API ونستقبل الرد
    // دلوقتي بنرجع داتا وهمية عشان نختبر
    await Future.delayed(const Duration(seconds: 5)); // بنحاكي وقت التحليل

    return const SkinAnalysisResult(
      score: 85,
      scoreLabel: 'Excellent',
      skinType: 'Oily Skin',
      skinMatch: 94,
      concerns: [
        SkinConcern('Acne', 87),
        SkinConcern('Dark Spots', 74),
        SkinConcern('Enlarged Pores', 81),
      ],
    );
  }
}
