import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';

class MockTrainingRepository implements TrainingRepository {
  const MockTrainingRepository();

  @override
  Future<List<TrainingSession>> loadSessions() async => const [
        TrainingSession(day: '?????', topic: 'DFS, Graphs ? BFS', minutes: 120, problems: 3),
        TrainingSession(day: '?????', topic: 'Dijkstra ????? ????', minutes: 120, problems: 3),
        TrainingSession(day: '???????', topic: 'DP ? ????? ??? state', minutes: 120, problems: 3),
        TrainingSession(day: '????????', topic: 'DP ??? ?????', minutes: 120, problems: 3),
      ];

  @override
  Future<List<TrainingProblem>> loadProblems() async => const [
        TrainingProblem(code: 'A', title: '????? ????', rating: 800),
        TrainingProblem(code: 'B', title: '????? ????????', rating: 1200),
        TrainingProblem(code: 'C', title: '??? ??? ??????', rating: 1500),
        TrainingProblem(code: 'D', title: '???? ???????', rating: 1700),
        TrainingProblem(code: 'E', title: '???? ????????', rating: 1900),
      ];
}
