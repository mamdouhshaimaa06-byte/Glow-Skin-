class SkinAnalysisResult {
  final int score;
  final String scoreLabel;
  final String skinType;
  final int skinMatch;
  final List<SkinConcern> concerns;

  const SkinAnalysisResult({
    required this.score,
    required this.scoreLabel,
    required this.skinType,
    required this.skinMatch,
    required this.concerns,
  });
}

class SkinConcern {
  final String name;
  final int percent;

  const SkinConcern(this.name, this.percent);
}
