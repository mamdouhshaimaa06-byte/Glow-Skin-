import 'package:flutter/foundation.dart';
import 'package:glow_skin/features/routine/data/routine_api.dart';
import 'package:glow_skin/features/routine/logic/models/routine_step.dart';

class RoutineController extends ChangeNotifier {
  RoutineController({bool regenerate = false}) {
    _init(regenerate);
  }

  /// SD-07 (القرار كله على السيرفر، التطبيق بيعرض النتيجة بس):
  /// 1. بعد تحليل جديد → نطلب من السيرفر يبني الروتين من آخر تحليل.
  /// 2. نجيب الروتين.
  /// 3. لو مفيش روتين (404) → نطلب البناء مرة واحدة.
  ///    - السيرفر بيرجّع 404 + code = no_analysis لو المستخدمة ما عملتش تحليل
  ///      → needsScan = true والشاشة تقول "اعملي تحليل الأول".
  Future<void> _init(bool regenerate) async {
    _isLoading = true;
    notifyListeners();

    if (regenerate) {
      final built = await RoutineApi.generateRoutine();
      _needsScan = built['code'] == 'no_analysis';
    }
    if (!_needsScan) {
      await _load();
      if (_noRoutine && !regenerate) {
        final built = await RoutineApi.generateRoutine();
        _needsScan = built['code'] == 'no_analysis';
        if (built['success'] == true) await _load();
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  /// آخر GET رجّع 404 (مفيش روتين محفوظ)
  bool _noRoutine = false;

  /// المستخدمة لسه ما عملتش ولا تحليل
  bool _needsScan = false;
  bool get needsScan => _needsScan;

  List<RoutineStep> _steps = [];
  bool _isLoading = true;
  String _period = 'morning';
  List<String> _concerns = [];
  String? _skinType;

  List<RoutineStep> get steps => _steps;
  bool get isLoading => _isLoading;
  String get period => _period;
  List<String> get concerns => _concerns;
  String? get skinType => _skinType;
  int get completedCount => _steps.where((s) => s.completed).length;

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await RoutineApi.getRoutine(period: _period);
      _noRoutine =
          result['success'] != true && result['errorType'] == 'rejected';
      if (result['success']) {
        final data = result['data'] as Map<String, dynamic>;
        _steps =
            (data['steps'] as List?)
                ?.map((s) => RoutineStep.fromJson(s))
                .toList() ??
            [];
        _concerns = (data['concerns'] as List?)?.cast<String>() ?? [];
        _skinType = data['skinType'];
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changePeriod(String period) async {
    _period = period;
    await _load();
  }

  Future<void> toggleStep(int index) async {
    if (index < 0 || index >= _steps.length) return;
    final step = _steps[index];
    _steps[index] = step.copyWith(completed: !step.completed);
    notifyListeners();
    await RoutineApi.completeStep(step.id, completed: !step.completed);
  }
}
