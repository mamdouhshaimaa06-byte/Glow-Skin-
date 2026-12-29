import 'package:glow_skin/features/routine/data/routine_api.dart';

/// خطوات النهارده في فترة واحدة
class PeriodSummary {
  const PeriodSummary({required this.done, required this.total});

  final int done;
  final int total;

  bool get notStarted => done == 0;
  bool get finished => total > 0 && done >= total;
}

/// اللي كروت الروتين في الرئيسية محتاجاه
class RoutineSummary {
  const RoutineSummary({
    this.morning,
    this.evening,
    this.streak = 0,
    this.week = const [],
  });

  /// null = مفيش روتين لسه (لازم تحليل الأول)
  final PeriodSummary? morning;
  final PeriodSummary? evening;

  /// أيام متتالية خلصت فيها كل الخطوات — FR-25
  final int streak;

  /// آخر 7 أيام (الأقدم الأول): true = خلّصت اليوم ده
  final List<bool> week;
}

/// Routine module → Logic: ملخص النهارده (للرئيسية)
class RoutineSummaryLoader {
  RoutineSummaryLoader._();

  /// آخر 7 أيام بس (الأقدم الأول): true = خلّصت اليوم ده
  static Future<List<bool>> loadWeek() async {
    final r = await RoutineApi.getProgress(days: 7);
    if (r['success'] != true) return const [];
    final days = ((r['data'] as Map?)?['days'] as List?) ?? const [];
    return [
      for (final d in days)
        (d['total'] ?? 0) > 0 && (d['completed'] ?? 0) >= (d['total'] ?? 0),
    ];
  }

  /// الصباح والمساء والـ streak، التلاتة في نفس الوقت (PERF)
  static Future<RoutineSummary> load() async {
    final r = await Future.wait([
      RoutineApi.getRoutine(period: 'morning'),
      RoutineApi.getRoutine(period: 'evening'),
      RoutineApi.getProgress(days: 7),
    ]);

    PeriodSummary? period(Map<String, dynamic> res) {
      if (res['success'] != true || res['data'] is! Map) return null;
      // السيرفر بيرجّع progress: {completed, total} لخطوات النهارده
      final p = res['data']['progress'] as Map?;
      final total = (p?['total'] ?? 0) as int;
      if (total == 0) return null;
      return PeriodSummary(done: (p?['completed'] ?? 0) as int, total: total);
    }

    final progress = r[2]['success'] == true
        ? r[2]['data'] as Map<String, dynamic>?
        : null;
    final days = (progress?['days'] as List?) ?? const [];
    return RoutineSummary(
      morning: period(r[0]),
      evening: period(r[1]),
      streak: (progress?['streak'] ?? 0) as int,
      week: [
        for (final d in days)
          (d['total'] ?? 0) > 0 && (d['completed'] ?? 0) >= (d['total'] ?? 0),
      ],
    );
  }
}
