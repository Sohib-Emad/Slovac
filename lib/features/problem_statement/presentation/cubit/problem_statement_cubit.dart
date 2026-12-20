// State management for the problem-statement screen and its four-step visual explanation.
//
// The Cubit fetches the problem content, holds the current step and frame numbers,
// and runs automatic advancement between frames with a timer when "Play" is pressed,
// stopping it on pause, manual navigation, or closing the screen.
// The screen only displays the state and sends user actions.

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_problem_statement_repository.dart';
import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

/// The state of the problem-statement screen at a given moment; immutable, changing via new copies.
class ProblemStatementState extends Equatable {
  /// Creates a default state: no content yet, at the third step as in
  /// the Figma frame (step 3 of 4), autoplay off, and no error.
  const ProblemStatementState({
    this.statement,
    this.step = 0,
    this.frame = 0,
    this.playing = false,
    this.loading = false,
    this.error,
  });

  /// The problem content after it arrives, or null while loading or on error.
  final ProblemStatement? statement;

  /// The current step number, from zero to three (the four steps).
  final int step;

  /// The current frame number inside the current step, starting from zero.
  final int frame;

  /// Whether frame autoplay is currently running.
  final bool playing;

  /// Whether the content is currently loading.
  final bool loading;

  /// An Arabic error message ready to display when loading fails, or null on success.
  final String? error;

  /// The number of frames in the current step, or zero before the content arrives.
  int get frameCount => statement?.steps[step].frames.length ?? 0;

  /// Whether we are at the first frame of the first step, so there is no previous.
  bool get isFirst => step == 0 && frame == 0;

  /// Whether we are at the last frame of the last step, so there is no next.
  bool get isLast =>
      statement != null &&
      step == statement!.steps.length - 1 &&
      frame == frameCount - 1;

  /// Produces a new copy of the state with only the passed fields replaced.
  ///
  /// The [error] field is passed explicitly every time (a value or null) so an old
  /// error does not stay visible after a later successful load.
  ProblemStatementState copyWith({
    ProblemStatement? statement,
    int? step,
    int? frame,
    bool? playing,
    bool? loading,
    String? error,
  }) {
    return ProblemStatementState(
      statement: statement ?? this.statement,
      step: step ?? this.step,
      frame: frame ?? this.frame,
      playing: playing ?? this.playing,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  /// The fields on which equality of two states is based.
  @override
  List<Object?> get props => [statement, step, frame, playing, loading, error];
}

/// Visual-explanation logic: loading, navigating between steps and frames, and playback.
class ProblemStatementCubit extends Cubit<ProblemStatementState> {
  /// Creates the Cubit and starts loading the problem content immediately.
  ///
  /// The repository is injectable for tests or API wiring, and is a mock by default.
  ProblemStatementCubit([
    ProblemStatementRepository repository =
        const SupabaseProblemStatementRepository(),
    this.problemCode = '1730C',
  ])  : _repository = repository,
        super(const ProblemStatementState()) {
    load();
  }

  /// The problem-content fetching source, through the contract only.
  final ProblemStatementRepository _repository;

  /// The code of the problem to explain, arriving from the problem list.
  final String problemCode;

  /// The autoplay timer while playing, or null when stopped.
  Timer? _timer;

  /// How long each frame is shown during autoplay before moving to the next.
  static const _frameDuration = Duration(milliseconds: 1800);

  /// Fetches the problem content and shows the explanation at its default step (the third).
  ///
  /// No new state is emitted if the Cubit is closed while waiting for the fetch.
  Future<void> load() async {
    _stopTimer();
    emit(const ProblemStatementState(loading: true));
    try {
      final statement = await _repository.getStatement(problemCode);
      if (isClosed) return;
      emit(ProblemStatementState(statement: statement));
    } catch (_) {
      if (isClosed) return;
      emit(
        const ProblemStatementState(
          error: 'ماقدرناش نحمّل نص المسألة. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// Moves to a specific step when its card is tapped, from its first frame,
  /// and stops autoplay so the user stays in control.
  void selectStep(int step) {
    final statement = state.statement;
    if (statement == null || step < 0 || step >= statement.steps.length) {
      return;
    }
    _stopTimer();
    emit(state.copyWith(step: step, frame: 0, playing: false));
  }

  /// Advances one frame, moving to the first frame of the next step at the
  /// end of the current step's frames. Does nothing at the last frame.
  void next() {
    if (state.statement == null || state.isLast) return;
    if (state.frame < state.frameCount - 1) {
      emit(state.copyWith(frame: state.frame + 1));
    } else {
      emit(state.copyWith(step: state.step + 1, frame: 0));
    }
  }

  /// Goes back one frame, moving to the last frame of the previous step at the
  /// start of the current step's frames. Does nothing at the first frame.
  void previous() {
    if (state.statement == null || state.isFirst) return;
    _stopTimer();
    if (state.frame > 0) {
      emit(state.copyWith(frame: state.frame - 1, playing: false));
    } else {
      final previousStep = state.step - 1;
      final lastFrame = state.statement!.steps[previousStep].frames.length - 1;
      emit(
        state.copyWith(step: previousStep, frame: lastFrame, playing: false),
      );
    }
  }

  /// Toggles autoplay: starts or stops it depending on the current state.
  ///
  /// If we are at the last frame and the user presses play, the explanation starts from
  /// the first step and first frame again instead of nothing happening.
  void togglePlay() {
    if (state.statement == null) return;
    if (state.playing) {
      _stopTimer();
      emit(state.copyWith(playing: false));
      return;
    }
    if (state.isLast) {
      emit(state.copyWith(step: 0, frame: 0, playing: true));
    } else {
      emit(state.copyWith(playing: true));
    }
    _timer = Timer.periodic(_frameDuration, (_) {
      // On reaching the last frame, playback stops on its own without passing the end.
      if (state.isLast) {
        _stopTimer();
        emit(state.copyWith(playing: false));
      } else {
        next();
      }
    });
  }

  /// Stops the autoplay timer if it is running, without changing the state.
  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// When the Cubit is closed we cancel the timer so it does not run after leaving the screen.
  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}
