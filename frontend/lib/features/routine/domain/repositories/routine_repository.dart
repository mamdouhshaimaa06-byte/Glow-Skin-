import '../entities/routine_step.dart';

abstract class RoutineRepository {
  Future<List<RoutineStep>> getRoutineSteps();
  Future<void> saveRoutine(List<RoutineStep> steps);
}
