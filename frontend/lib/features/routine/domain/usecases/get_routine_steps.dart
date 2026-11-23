import '../entities/routine_step.dart';
import '../repositories/routine_repository.dart';

class GetRoutineSteps {
  final RoutineRepository repository;
  GetRoutineSteps(this.repository);

  Future<List<RoutineStep>> call() {
    return repository.getRoutineSteps();
  }
}
