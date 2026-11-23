class ConcernScore {
  const ConcernScore(this.label, this.percent);
  final String label;
  final int percent;
}

class LastAnalysis {
  const LastAnalysis({
    required this.date,
    required this.skinType,
    required this.score,
    required this.concerns,
  });

  final String date;
  final String skinType;
  final int score;
  final List<ConcernScore> concerns;
}

// بيانات من التصميم، تتبدل بالحقيقية بعدين
const defaultLastAnalysis = LastAnalysis(
  date: 'Oct 12, 2026',
  skinType: 'Oily skin',
  score: 85,
  concerns: [
    ConcernScore('Acne', 87),
    ConcernScore('Dark spots', 74),
    ConcernScore('Pores', 81),
  ],
);
