import 'package:equatable/equatable.dart';

enum RaceDifficulty { easy, medium, fast }

enum RacePhase { ready, countdown, running, finished }

class RaceProblem extends Equatable {
  const RaceProblem({
    required this.code,
    required this.title,
    required this.topic,
    required this.points,
  });
  final String code;
  final String title;
  final String topic;
  final int points;
  @override
  List<Object?> get props => [code, title, topic, points];
}

class RaceProblemResult extends Equatable {
  const RaceProblemResult({
    required this.problem,
    required this.seconds,
    required this.solved,
  });
  final RaceProblem problem;
  final int seconds;
  final bool solved;
  @override
  List<Object?> get props => [problem, seconds, solved];
}

class RaceReport extends Equatable {
  const RaceReport({
    required this.playerSeconds,
    required this.ghostSeconds,
    required this.results,
    required this.playerPoints,
    required this.ghostPoints,
  });
  final int playerSeconds;
  final int ghostSeconds;
  final List<RaceProblemResult> results;
  final int playerPoints;
  final int ghostPoints;
  bool get playerWon =>
      playerPoints > ghostPoints ||
      (playerPoints == ghostPoints && playerSeconds <= ghostSeconds);
  @override
  List<Object?> get props =>
      [playerSeconds, ghostSeconds, results, playerPoints, ghostPoints];
}
