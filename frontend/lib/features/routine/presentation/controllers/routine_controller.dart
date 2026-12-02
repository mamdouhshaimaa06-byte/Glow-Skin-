import 'package:flutter/foundation.dart';
import 'package:glow_skin/core/services/api_service.dart';
import '../../domain/entities/routine_step.dart';

class RoutineController extends ChangeNotifier {
  RoutineController() {
    _load();
  }

  List<RoutineStep> _steps = [];
  bool _isLoading = true;
  String _period = 'morning';
  List<String> _concerns = [];
  String? _skinType;
  bool _isSaved = false;

  List<RoutineStep> get steps => _steps;
  bool get isLoading => _isLoading;
  String get period => _period;
  List<String> get concerns => _concerns;
  String? get skinType => _skinType;
  bool get isSaved => _isSaved;
  int get completedCount => _steps.where((s) => s.completed).length;

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await ApiService.getRoutine(period: _period);
      if (result['success']) {
        final data = result['data'] as Map<String, dynamic>;
        _steps =
            (data['steps'] as List?)
                ?.map((s) => RoutineStep.fromJson(s))
                .toList() ??
            [];
        _concerns = (data['concerns'] as List?)?.cast<String>() ?? [];
        _skinType = data['skinType'];
        _isSaved = data['isSaved'] ?? false;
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
    await ApiService.completeStep(step.id, completed: !step.completed);
  }

  Future<void> save() async {
    final result = await ApiService.saveRoutine();
    if (result['success']) {
      _isSaved = true;
      notifyListeners();
    }
  }
}
