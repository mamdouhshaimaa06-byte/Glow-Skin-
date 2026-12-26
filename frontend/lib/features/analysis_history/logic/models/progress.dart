/// درجة البشرة في تحليل واحد
class ScorePoint {
  const ScorePoint({required this.analysisId, required this.date, required this.score});

  final int analysisId;
  final DateTime date;
  final int score;
}

/// اللي صفحة "تقدم بشرتك" بتعرضه
class ProgressSummary {
  const ProgressSummary({
    required this.points,
    this.changeFromPrevious,
    this.improvedConcerns = const [],
    this.total = 0,
  });

  /// من الأقدم للأحدث
  final List<ScorePoint> points;

  /// آخر درجة ناقص اللي قبلها (null لو تحليل واحد بس)
  final int? changeFromPrevious;

  /// مفاتيح المشاكل اللي قلّت من أول تحليل لآخر تحليل (acne, blackheads ...)
  final List<String> improvedConcerns;

  final int total;

  bool get isEmpty => points.isEmpty;
  ScorePoint? get latest => points.isEmpty ? null : points.last;
}

/// سطر واحد في "سجل تحليلات البشرة"
class AnalysisEntry {
  const AnalysisEntry({
    required this.id,
    required this.date,
    required this.score,
    required this.skinType,
    required this.concernKeys,
    this.changeFromPrevious,
    this.isFirst = false,
  });

  final int id;
  final DateTime date;
  final int score;
  final String skinType;
  final List<String> concernKeys;

  /// الدرجة ناقص التحليل اللي قبله
  final int? changeFromPrevious;

  /// أول تحليل للمستخدمة خالص
  final bool isFirst;

  AnalysisEntry copyWith({int? changeFromPrevious, bool? isFirst}) => AnalysisEntry(
    id: id,
    date: date,
    score: score,
    skinType: skinType,
    concernKeys: concernKeys,
    changeFromPrevious: changeFromPrevious ?? this.changeFromPrevious,
    isFirst: isFirst ?? this.isFirst,
  );

  factory AnalysisEntry.fromJson(Map<String, dynamic> j) => AnalysisEntry(
    id: j['id'] ?? 0,
    date: DateTime.tryParse(j['createdAt'] ?? '')?.toLocal() ?? DateTime.now(),
    score: (j['skinScore'] ?? 0) as int,
    skinType: (j['skinType'] ?? '').toString(),
    concernKeys: (j['concernNames'] as List?)?.cast<String>() ?? const [],
  );
}
