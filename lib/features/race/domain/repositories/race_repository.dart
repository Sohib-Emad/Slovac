// Contract for the ghost-race data source.
//
// The screen and the Cubit deal only with this interface, so they do not know whether the
// ghost is a local simulation or a real service later; swapping the implementation is enough.

import '../entities/race.dart';

/// Race data source: the problems, ghost speed, and building the end report.
abstract class RaceRepository {
  /// The five race problems in their order of appearance in the "Race problems" list:
  /// the local race definition (codes and points) before loading their real titles
  /// and topics from the database.
  List<RaceProblem> get problems;

  /// Fetches race problem titles and topics from the problems table,
  /// and returns the local definition itself if fetching fails.
  Future<List<RaceProblem>> loadProblems();

  /// Amount of ghost progress in one second (a ratio of track length)
  /// according to the chosen difficulty level.
  double ghostSpeed(RaceDifficulty difficulty);

  /// Builds the post-race report from the player and ghost times and the number of problems
  /// each actually solved at the finish moment.
  RaceReport buildReport({
    required int playerSeconds,
    required int ghostSeconds,
    required RaceDifficulty difficulty,
    required int playerSolved,
    required int ghostSolved,
  });

  /// Records the start of a new race in the database when a session is available.
  Future<void> recordStart(RaceDifficulty difficulty);

  /// Records the race finish, its result, and its report in the database.
  Future<void> recordFinish(RaceReport report, RaceDifficulty difficulty);
}
