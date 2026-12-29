import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:glow_skin/features/analysis_history/data/history_api.dart';
import 'package:glow_skin/features/analysis_history/logic/models/progress.dart';

/// AnalysisHistory module → Logic layer (ProgressCalculator) — SD-09
class ProgressCalculator {
  ProgressCalculator._();

  /// null لو الطلب فشل.
  /// الرسم وآخر تحليل (بالمشاكل والصورة) في نفس الوقت (PERF)
  static Future<ProgressSummary?> load() async {
    final res = await Future.wait([
      HistoryApi.getProgress(),
      HistoryApi.getAnalyses(page: 1, perPage: 1),
    ]);
    final r = res[0];
    if (r['success'] != true) return null;
    final data = r['data'] as Map<String, dynamic>;

    AnalysisEntry? latestEntry;
    int? allTotal;
    if (res[1]['success'] == true) {
      final list = res[1]['data'] as Map<String, dynamic>;
      allTotal = list['total'] as int?;
      final items = (list['items'] as List?) ?? const [];
      if (items.isNotEmpty) {
        latestEntry = AnalysisEntry.fromJson(
          items.first as Map<String, dynamic>,
        );
      }
    }

    final points = ((data['points'] as List?) ?? const [])
        .map(
          (p) => ScorePoint(
            analysisId: p['id'] ?? 0,
            date:
                DateTime.tryParse(p['date'] ?? '')?.toLocal() ?? DateTime.now(),
            score: (p['skinScore'] ?? 0) as int,
          ),
        )
        .toList();

    final change = points.length >= 2
        ? points.last.score - points[points.length - 2].score
        : null;

    // مشكلة "قلّت" لو شدتها في آخر تحليل أقل من أول تحليل
    final improved = <String>[];
    for (final p in (data['problems'] as List?) ?? const []) {
      final series = (p['series'] as List?) ?? const [];
      if (series.length < 2) continue;
      final first = (series.first['level'] ?? 0) as int;
      final last = (series.last['level'] ?? 0) as int;
      if (last < first) improved.add((p['key'] ?? '').toString());
    }

    return ProgressSummary(
      points: points,
      changeFromPrevious: change,
      improvedConcerns: improved,
      total: allTotal ?? data['count'] ?? points.length,
      latestEntry: latestEntry,
    );
  }

  /// صورة التحليل، null لو مفيش أو فشلت
  static Future<Uint8List?> loadPhoto(int? photoId) async =>
      photoId == null ? null : HistoryApi.getPhotoBytes(photoId);
}

/// سجل التحليلات: 20 في كل مرة، والباقي لما المستخدمة توصل لآخر الليستة (PERF)
class AnalysisHistoryController extends ChangeNotifier {
  AnalysisHistoryController() {
    loadMore();
  }

  static const _perPage = 20;

  final List<AnalysisEntry> _entries = [];
  int _page = 0;
  int _total = 0;
  bool _loading = false;
  bool _failed = false;

  List<AnalysisEntry> get entries => List.unmodifiable(_entries);
  int get total => _total;
  bool get isLoading => _loading;
  bool get failed => _failed;
  bool get hasMore => _page == 0 || _entries.length < _total;

  Future<void> loadMore() async {
    if (_loading || !hasMore) return;
    _loading = true;
    _failed = false;
    notifyListeners();

    final r = await HistoryApi.getAnalyses(page: _page + 1, perPage: _perPage);
    if (r['success'] == true) {
      final data = r['data'] as Map<String, dynamic>;
      _page++;
      _total = data['total'] ?? 0;
      _entries.addAll(
        ((data['items'] as List?) ?? const []).map(
          (j) => AnalysisEntry.fromJson(j as Map<String, dynamic>),
        ),
      );
      _computeChanges();
    } else {
      _failed = true;
    }
    _loading = false;
    notifyListeners();
  }

  /// كل تحليل مقارنةً باللي قبله (الليستة من الأحدث للأقدم)
  void _computeChanges() {
    for (var i = 0; i < _entries.length; i++) {
      final older = i + 1 < _entries.length ? _entries[i + 1] : null;
      _entries[i] = _entries[i].copyWith(
        changeFromPrevious: older == null
            ? null
            : _entries[i].score - older.score,
        isFirst: older == null && _entries.length >= _total,
      );
    }
  }
}
