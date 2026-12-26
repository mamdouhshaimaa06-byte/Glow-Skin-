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

  /// يبني النتيجة من رد /upload/analyze:
  /// { photo_id, skin_type, confidence, concerns: [...], top_concerns: [...] }
  /// صفحة النتيجة بتعرض top_concerns (أعلى ٣)، ولو السيرفر قديم بنرجع لـ concerns.
  factory SkinAnalysisResult.fromApiJson(Map<String, dynamic> json) {
    final concernsRaw =
        (json['top_concerns'] as List?) ?? (json['concerns'] as List?) ?? [];

    final concerns = concernsRaw.map((c) {
      final raw = (c['key'] ?? c['name'] ?? 'unknown').toString();
      return SkinConcern(
        raw, // الاسم الخام (snake_case)
        (((c['confidence'] ?? 0) as num) * 100).round(),
        severity: c['severity']?.toString(),
      );
    }).toList();

    final confidence = (((json['confidence'] ?? 0) as num) * 100).round();

    // الـ score بيتحسب على السيرفر (SkinScorer في scoring.py) من 0 لـ 100
    final score = ((json['skin_score'] ?? 0) as num).round();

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
  final String name; // خام (snake_case) زي ما الـ AI رجّعه
  final int percent;

  /// من السيرفر: High / Moderate / Mild (السيرفر هو اللي بيحددها)
  final String? severity;

  const SkinConcern(this.name, this.percent, {this.severity});

  /// اسم للعرض فقط: "dark_spots" → "Dark Spots"
  String get displayName => name
      .split('_')
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
