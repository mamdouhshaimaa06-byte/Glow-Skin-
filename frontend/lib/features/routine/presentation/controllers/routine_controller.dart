import 'package:flutter/foundation.dart';
import '../../domain/entities/routine_step.dart';
import '../../domain/usecases/get_routine_steps.dart';

class RoutineController extends ChangeNotifier {
  final GetRoutineSteps getRoutineSteps;

  RoutineController({required this.getRoutineSteps}) {
    _load();
  }

  List<RoutineStep> _steps = [];
  bool _isLoading = true;

  List<RoutineStep> get steps => _steps;
  bool get isLoading => _isLoading;
  int get completedCount => _steps.where((s) => s.isCompleted).length;

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _steps = await getRoutineSteps();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleStep(int index) {
    if (index < 0 || index >= _steps.length) return;
    _steps[index] = _steps[index].copyWith(
      isCompleted: !_steps[index].isCompleted,
    );
    notifyListeners();
  }

  Future<void> save() async {
    // TODO: call repository.saveRoutine(_steps)
  }
}
