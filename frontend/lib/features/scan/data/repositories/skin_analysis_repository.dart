class SkinAnalysisResult {
  final int score;
  final String scoreLabel;
  final String skinType;
  final int skinMatch;
  final List<SkinConcern> concerns;
  final int? photoId;

  const SkinAnalysisResult({
    required this.score,
    required this.scoreLabel,
    required this.skinType,
    required this.skinMatch,
    required this.concerns,
    this.photoId,
  });

  /// يبني النتيجة من رد /upload/analyze الحقيقي:
  /// { photo_id, skin_type, confidence, concerns: [{name, confidence}] }
  factory SkinAnalysisResult.fromApiJson(Map<String, dynamic> json) {
    final concernsRaw = (json['concerns'] as List?) ?? [];
    final concerns = concernsRaw.map((c) {
      final raw = (c['name'] ?? 'unknown').toString();
      return SkinConcern(
        raw, // 👈 نخزّن الاسم الخام (snake_case) عشان يتبعت للـ routine
        (((c['confidence'] ?? 0) as num) * 100).round(), // 👈 التصحيح
      );
    }).toList();

    final confidence = (((json['confidence'] ?? 0) as num) * 100).round();
    // الـ AI مبيرجعش score، فبنستخدم متوسط ثقة الـ concerns
    // لو مفيش concerns، بنستخدم confidence
    final score = concerns.isEmpty
        ? confidence
        : (concerns.map((c) => c.percent).reduce((a, b) => a + b) /
                  concerns.length)
              .round();

    return SkinAnalysisResult(
      score: score,
      scoreLabel: _labelForScore(score),
      skinType: _prettySkinType((json['skin_type'] ?? 'unknown').toString()),
      skinMatch: confidence,
      concerns: concerns,
      photoId: json['photo_id'] as int?,
    );
  }

  static String _prettySkinType(String raw) {
    final v = raw.toLowerCase();
    if (v.contains('oily')) return 'Oily Skin';
    if (v.contains('dry')) return 'Dry Skin';
    if (v.contains('comb')) return 'Combination Skin';
    if (v.contains('sens')) return 'Sensitive Skin';
    if (v.contains('normal')) return 'Normal Skin';
    return 'Unknown';
  }

  static String _labelForScore(int s) {
    if (s >= 80) return 'Excellent';
    if (s >= 60) return 'Good';
    if (s >= 40) return 'Fair';
    return 'Needs Care';
  }
}

class SkinConcern {
  final String name; // 👈 خام (snake_case) زي ما الـ AI رجّعه
  final int percent;

  const SkinConcern(this.name, this.percent);

  /// اسم للعرض فقط: "dark_spots" → "Dark Spots"
  String get displayName => name
      .split('_')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
