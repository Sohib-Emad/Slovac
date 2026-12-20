// Data entities for the ghost race (Race).
//
// These classes describe the screen data shape as in the Figma frame
// "06 Race — Miron Amgad": five problems with their codes and topics, the ghost
// difficulty level, race phases, and the post-race report.

import 'package:equatable/equatable.dart';

/// Speed level of the AI ghost the trainee chooses before starting.
enum RaceDifficulty {
  /// Slow ghost suited to a first try.
  easy,

  /// Ghost at roughly the trainee's own level, the default choice.
  medium,

  /// Fast ghost for someone who wants a harder challenge.
  fast,
}

/// Current race phase; by it the screen decides what to show in the black card.
enum RacePhase {
  /// Before starting: the screen shows the frame's default state and difficulty choice.
  ready,

  /// Short countdown (3, 2, 1) before the race starts.
  countdown,

  /// Race running: the timer and the two bars move every second.
  running,

  /// Race finished and its report ready in the "Race report" card.
  finished,
}

/// One of the five race problems.
class RaceProblem extends Equatable {
  const RaceProblem({
    required this.code,
    required this.title,
    required this.topic,
    required this.points,
  });

  /// Problem code as in the frame (e.g. 1730C).
  final String code;

  /// Problem title in Arabic.
  final String title;

  /// Problem topic (e.g. DP or Graphs), shown in the problem list
  /// and in the "Current problem" line below the black card.
  final String topic;

  /// Problem points when solved, summed into the player's and ghost's points.
  final int points;

  @override
  List<Object?> get props => [code, title, topic, points];
}

/// Trainee's result on one problem inside the post-race report.
class RaceProblemResult extends Equatable {
  const RaceProblemResult({
    required this.problem,
    required this.seconds,
    required this.solved,
  });

  /// The problem this result belongs to.
  final RaceProblem problem;

  /// Problem solve time in seconds, used in computing the average first solve.
  final int seconds;

  /// Was the problem actually solved before the race ended?
  final bool solved;

  @override
  List<Object?> get props => [problem, seconds, solved];
}

/// Post-race report: player and ghost times and points, and each problem's result.
class RaceReport extends Equatable {
  const RaceReport({
    required this.playerSeconds,
    required this.ghostSeconds,
    required this.results,
    required this.playerPoints,
    required this.ghostPoints,
  });

  /// Player's total race time in seconds (simulation time).
  final int playerSeconds;

  /// Ghost's total time in seconds.
  final int ghostSeconds;

  /// Each race problem's result in order.
  final List<RaceProblemResult> results;

  /// Total points of the player's solved problems.
  final int playerPoints;

  /// Total points of the ghost's solved problems.
  final int ghostPoints;

  /// Did the player win? By points first, and on a tie by the faster time.
  bool get playerWon =>
      playerPoints > ghostPoints ||
      (playerPoints == ghostPoints && playerSeconds <= ghostSeconds);

  /// Number of the player's solved problems in the report.
  int get playerSolvedCount => results.where((r) => r.solved).length;

  /// Average first-solve time in minutes, shown in a line of the race report.
  /// Returns zero if no problem was solved.
  int get averageFirstSolveMinutes {
    final solved = results.where((r) => r.solved).toList();
    if (solved.isEmpty) return 0;
    final totalSeconds = solved.fold(0, (sum, r) => sum + r.seconds);
    return (totalSeconds / solved.length / 60).round();
  }

  @override
  List<Object?> get props =>
      [playerSeconds, ghostSeconds, results, playerPoints, ghostPoints];
}
