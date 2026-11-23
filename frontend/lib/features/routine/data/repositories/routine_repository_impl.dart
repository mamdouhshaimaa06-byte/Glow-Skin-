import '../../domain/entities/routine_step.dart';
import '../../domain/repositories/routine_repository.dart';
import '../datasources/routine_local_datasource.dart';

class RoutineRepositoryImpl implements RoutineRepository {
  final RoutineLocalDataSource localDataSource;
  RoutineRepositoryImpl(this.localDataSource);

  @override
  Future<List<RoutineStep>> getRoutineSteps() {
    return localDataSource.getRoutineSteps();
  }

  @override
  Future<void> saveRoutine(List<RoutineStep> steps) async {
    // TODO: حفظ في SharedPreferences أو API
  }
}
