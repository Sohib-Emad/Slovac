import '../entities/race.dart';

/// واجهة بيانات السباق؛ يمكن استبدال المحاكي بخادم دون تغيير الواجهة.
abstract class RaceRepository {
  List<RaceProblem> get problems;
  double ghostSpeed(RaceDifficulty difficulty);
  RaceReport buildReport({
    required int playerSeconds,
    required int ghostSeconds,
    required RaceDifficulty difficulty,
  });
}
