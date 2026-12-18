import '../../domain/entities/race.dart';
import '../../domain/repositories/race_repository.dart';

/// بيانات تجريبية للسباق مع إيقاع شبح مختلف لكل مستوى.
class MockRaceRepository implements RaceRepository {
  const MockRaceRepository();
  @override
  List<RaceProblem> get problems => const [
        RaceProblem(
          code: 'A',
          title: 'مجموع بسيط',
          topic: 'Implementation',
          points: 500,
        ),
        RaceProblem(
          code: 'B',
          title: 'أقل وقت للوصول',
          topic: 'Dijkstra',
          points: 1000,
        ),
        RaceProblem(
          code: 'C',
          title: 'تقسيم المصفوفة',
          topic: 'Prefix Sum',
          points: 1000,
        ),
        RaceProblem(
          code: 'D',
          title: 'لعبة الأرقام',
          topic: 'DP',
          points: 1500,
        ),
      ];
  @override
  double ghostSpeed(RaceDifficulty difficulty) => switch (difficulty) {
        RaceDifficulty.easy => .018,
        RaceDifficulty.medium => .025,
        RaceDifficulty.fast => .034,
      };
  @override
  RaceReport buildReport({
    required int playerSeconds,
    required int ghostSeconds,
    required RaceDifficulty difficulty,
  }) {
    final solved = (playerSeconds / 13).floor().clamp(0, problems.length);
    final ghostSolved = (ghostSeconds / 12).floor().clamp(0, problems.length);
    return RaceReport(
      playerSeconds: playerSeconds,
      ghostSeconds: ghostSeconds,
      playerPoints:
          problems.take(solved).fold(0, (sum, item) => sum + item.points),
      ghostPoints:
          problems.take(ghostSolved).fold(0, (sum, item) => sum + item.points),
      results: [
        for (var i = 0; i < problems.length; i++)
          RaceProblemResult(
            problem: problems[i],
            seconds: 8 + i * 5 + (difficulty.index * 2),
            solved: i < solved,
          ),
      ],
    );
  }
}
