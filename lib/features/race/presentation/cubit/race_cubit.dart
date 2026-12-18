import 'dart:async';
import 'dart:math' as math;
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/mock_race_repository.dart';
import '../../domain/entities/race.dart';
import '../../domain/repositories/race_repository.dart';

class RaceState extends Equatable {
  const RaceState({
    this.phase = RacePhase.ready,
    this.difficulty = RaceDifficulty.medium,
    this.selectedProblem = 0,
    this.countdown = 3,
    this.seconds = 0,
    this.playerProgress = 0,
    this.ghostProgress = 0,
    this.playerSolved = 0,
    this.ghostSolved = 0,
    this.playerPoints = 0,
    this.ghostPoints = 0,
    this.report,
  });
  final RacePhase phase;
  final RaceDifficulty difficulty;
  final int selectedProblem,
      countdown,
      seconds,
      playerSolved,
      ghostSolved,
      playerPoints,
      ghostPoints;
  final double playerProgress, ghostProgress;
  final RaceReport? report;
  @override
  List<Object?> get props => [
        phase,
        difficulty,
        selectedProblem,
        countdown,
        seconds,
        playerProgress,
        ghostProgress,
        playerSolved,
        ghostSolved,
        playerPoints,
        ghostPoints,
        report,
      ];
  RaceState copyWith({
    RacePhase? phase,
    RaceDifficulty? difficulty,
    int? selectedProblem,
    int? countdown,
    int? seconds,
    double? playerProgress,
    double? ghostProgress,
    int? playerSolved,
    int? ghostSolved,
    int? playerPoints,
    int? ghostPoints,
    RaceReport? report,
  }) =>
      RaceState(
        phase: phase ?? this.phase,
        difficulty: difficulty ?? this.difficulty,
        selectedProblem: selectedProblem ?? this.selectedProblem,
        countdown: countdown ?? this.countdown,
        seconds: seconds ?? this.seconds,
        playerProgress: playerProgress ?? this.playerProgress,
        ghostProgress: ghostProgress ?? this.ghostProgress,
        playerSolved: playerSolved ?? this.playerSolved,
        ghostSolved: ghostSolved ?? this.ghostSolved,
        playerPoints: playerPoints ?? this.playerPoints,
        ghostPoints: ghostPoints ?? this.ghostPoints,
        report: report ?? this.report,
      );
}

/// يدير مراحل الاستعداد والعد التنازلي والسباق والنتيجة.
class RaceCubit extends Cubit<RaceState> {
  RaceCubit({RaceRepository repository = const MockRaceRepository()})
      : _repository = repository,
        super(const RaceState());
  final RaceRepository _repository;
  Timer? _timer;
  List<RaceProblem> get problems => _repository.problems;
  void chooseDifficulty(RaceDifficulty value) {
    if (state.phase == RacePhase.ready) emit(state.copyWith(difficulty: value));
  }

  void chooseProblem(int value) {
    if (state.phase == RacePhase.ready) {
      emit(state.copyWith(selectedProblem: value));
    }
  }

  void start() {
    _timer?.cancel();
    emit(
      state.copyWith(
        phase: RacePhase.countdown,
        countdown: 3,
        seconds: 0,
        playerProgress: 0,
        ghostProgress: 0,
        playerSolved: 0,
        ghostSolved: 0,
        playerPoints: 0,
        ghostPoints: 0,
        report: null,
      ),
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.countdown > 1) {
        emit(state.copyWith(countdown: state.countdown - 1));
        return;
      }
      timer.cancel();
      emit(state.copyWith(phase: RacePhase.running, countdown: 0));
      _runTick();
    });
  }

  void _runTick() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final seconds = state.seconds + 1;
      // تذبذب جيبي بسيط يجعل حركة سلو طبيعية مع الحفاظ على تقدم ثابت للأمام.
      final wobble =
          .0022 * math.sin(seconds * .78) + .001 * math.sin(seconds * .31);
      final ghost = (state.ghostProgress +
              _repository.ghostSpeed(state.difficulty) +
              wobble)
          .clamp(0.0, 1.0);
      final player =
          (state.playerProgress + .022 + .006 * math.sin(seconds * .42))
              .clamp(0.0, 1.0);
      final ghostSolved =
          (ghost * problems.length).floor().clamp(0, problems.length);
      final playerSolved =
          (player * problems.length).floor().clamp(0, problems.length);
      final playerPoints =
          problems.take(playerSolved).fold(0, (sum, item) => sum + item.points);
      final ghostPoints =
          problems.take(ghostSolved).fold(0, (sum, item) => sum + item.points);
      if (player >= 1 || ghost >= 1 || seconds >= 60) {
        timer.cancel();
        final report = _repository.buildReport(
          playerSeconds: seconds,
          ghostSeconds: (seconds * .92).round(),
          difficulty: state.difficulty,
        );
        emit(
          state.copyWith(
            phase: RacePhase.finished,
            seconds: seconds,
            playerProgress: player,
            ghostProgress: ghost,
            playerSolved: playerSolved,
            ghostSolved: ghostSolved,
            playerPoints: playerPoints,
            ghostPoints: ghostPoints,
            report: report,
          ),
        );
      } else {
        emit(
          state.copyWith(
            seconds: seconds,
            playerProgress: player,
            ghostProgress: ghost,
            playerSolved: playerSolved,
            ghostSolved: ghostSolved,
            playerPoints: playerPoints,
            ghostPoints: ghostPoints,
          ),
        );
      }
    });
  }

  void reset() {
    _timer?.cancel();
    emit(RaceState(difficulty: state.difficulty));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
