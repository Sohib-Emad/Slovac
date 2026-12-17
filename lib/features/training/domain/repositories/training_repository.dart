import '../entities/training_data.dart';

abstract interface class TrainingRepository {
  Future<List<TrainingSession>> loadSessions();
  Future<List<TrainingProblem>> loadProblems();
}
