// Local ghost-race simulation: ghost speed and building the end report.
//
// The five problems with the Figma frame "06 Race — Miron Amgad" codes and their titles
// and topics as they are in the problems table, ghost speed varying by
// difficulty level, and the end report built from the number of problems actually solved
// at the moment the race ends. Also used in tests.

import '../../domain/entities/race.dart';
import '../../domain/repositories/race_repository.dart';

/// Mock implementation of the [RaceRepository] contract with a local ghost simulation.
class MockRaceRepository implements RaceRepository {
  const MockRaceRepository();

  /// The five race problems with the frame codes and topics, with points graded
  /// by each problem's difficulty.
  @override
  List<RaceProblem> get problems => const [
        RaceProblem(
          code: '1730C',
          title: 'أكبر مجموع من غير تجاور',
          topic: 'DP',
          points: 500,
        ),
        RaceProblem(
          code: '1846E',
          title: 'اختيار الأنشطة',
          topic: 'Greedy',
          points: 1000,
        ),
        RaceProblem(
          code: '1791F',
          title: 'مكونات متصلة',
          topic: 'Graphs',
          points: 1000,
        ),
        RaceProblem(
          code: '1705E',
          title: 'أقصر دورة',
          topic: 'Graphs',
          points: 1500,
        ),
        RaceProblem(
          code: '1741B',
          title: 'تقسيم المصفوفة',
          topic: 'Math',
          points: 1500,
        ),
      ];

  /// The local simulation fetches nothing; it returns its definition as-is.
  @override
  Future<List<RaceProblem>> loadProblems() async => problems;

  /// Approximate ghost progress per second as a track ratio,
  /// matching its one-character-per-pulse typing pace (about
  /// 2.4, 3.3, and 5.3 characters per second by level). The race
  /// itself derives progress from typed characters, not this.
  @override
  double ghostSpeed(RaceDifficulty difficulty) => switch (difficulty) {
        RaceDifficulty.easy => .0025,
        RaceDifficulty.medium => .0035,
        RaceDifficulty.fast => .0055,
      };

  @override
  RaceReport buildReport({
    required int playerSeconds,
    required int ghostSeconds,
    required RaceDifficulty difficulty,
    required int playerSolved,
    required int ghostSolved,
  }) {
    // Clamping both numbers to the problem-list bounds as a precaution against any odd values.
    final solved = playerSolved.clamp(0, problems.length);
    final ghost = ghostSolved.clamp(0, problems.length);

    // Realistic solve times in minutes for each problem, increasing with the chosen difficulty,
    // with the average first solve among them about 18 minutes as in the frame report.
    const solveMinutes = [14, 18, 22, 26, 30];

    return RaceReport(
      playerSeconds: playerSeconds,
      ghostSeconds: ghostSeconds,
      // Points are the sum of the solved problems' points for each side.
      playerPoints:
          problems.take(solved).fold(0, (sum, item) => sum + item.points),
      ghostPoints:
          problems.take(ghost).fold(0, (sum, item) => sum + item.points),
      results: [
        for (var i = 0; i < problems.length; i++)
          RaceProblemResult(
            problem: problems[i],
            seconds: (solveMinutes[i] + difficulty.index * 2) * 60,
            solved: i < solved,
          ),
      ],
    );
  }

  /// The mock simulation records nothing in any database.
  @override
  Future<void> recordStart(RaceDifficulty difficulty) async {}

  @override
  Future<void> recordFinish(
    RaceReport report,
    RaceDifficulty difficulty,
  ) async {}
}
