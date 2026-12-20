// Training screen Cubit: loads the week plan and manages the contest-simulation timer.
//
// The timer starts at two hours as in the Figma frame, and the "Start simulation" button runs it,
// pauses it, and resumes it, so the simulation is a real function, not a decorative button.

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_training_repository.dart';
import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';

/// Full contest-simulation duration: two hours as in the Figma frame.
const simulationDuration = Duration(hours: 2);

/// Training screen state: plan data, loading and error state, and the simulation timer.
class TrainingState extends Equatable {
  const TrainingState({
    this.plan,
    this.loading = false,
    this.error,
    this.simulationRemaining = simulationDuration,
    this.simulationRunning = false,
  });

  /// Week-plan data after loading, or null before loading completes.
  final TrainingPlanData? plan;

  /// Is plan data loading right now?
  final bool loading;

  /// Arabic error message shown to the user when loading fails, or null.
  final String? error;

  /// Time remaining in the contest simulation.
  final Duration simulationRemaining;

  /// Is the simulation timer running right now?
  final bool simulationRunning;

  /// Remaining time in HH:MM:SS format as shown in the black card.
  String get simulationClock {
    final total = simulationRemaining.inSeconds;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(total ~/ 3600)}:${two((total % 3600) ~/ 60)}:'
        '${two(total % 60)}';
  }

  /// A new copy of the state with only the passed fields changed.
  TrainingState copyWith({
    TrainingPlanData? plan,
    bool? loading,
    String? error,
    bool clearError = false,
    Duration? simulationRemaining,
    bool? simulationRunning,
  }) =>
      TrainingState(
        plan: plan ?? this.plan,
        loading: loading ?? this.loading,
        error: clearError ? null : error ?? this.error,
        simulationRemaining: simulationRemaining ?? this.simulationRemaining,
        simulationRunning: simulationRunning ?? this.simulationRunning,
      );

  @override
  List<Object?> get props => [
        plan,
        loading,
        error,
        simulationRemaining,
        simulationRunning,
      ];
}

/// Manages loading the training plan and running/pausing the contest-simulation timer.
class TrainingCubit extends Cubit<TrainingState> {
  TrainingCubit({
    TrainingRepository repository = const SupabaseTrainingRepository(),
  })  : _repository = repository,
        super(const TrainingState());

  final TrainingRepository _repository;

  /// Timer; cancelled on pause and when the Cubit closes.
  Timer? _timer;

  /// Loads the week plan from the repository, turning any failure into a clear Arabic message.
  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final plan = await _repository.loadPlan();
      emit(state.copyWith(plan: plan, loading: false));
    } catch (_) {
      emit(
        state.copyWith(
          loading: false,
          error: 'تعذر تحميل خطة التدريب. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// Marks a session as completed in the UI and saves it in the database.
  Future<void> completeSession(TrainingSession session) async {
    final plan = state.plan;
    if (plan == null || session.status == TrainingSessionStatus.done) return;
    final sessions = [
      for (final item in plan.sessions)
        if (item.day == session.day && item.task == session.task)
          TrainingSession(
            day: item.day,
            task: item.task,
            status: TrainingSessionStatus.done,
          )
        else
          item,
    ];
    final doneCount =
        sessions.where((s) => s.status == TrainingSessionStatus.done).length;
    emit(
      state.copyWith(
        plan: TrainingPlanData(
          weekLabel: plan.weekLabel,
          sessions: sessions,
          commitmentPercent: sessions.isEmpty
              ? 0
              : (doneCount * 100 / sessions.length).round(),
          commitmentDeltaPercent: plan.commitmentDeltaPercent,
          hoursDone: doneCount * 1.5,
          hoursGoal: plan.hoursGoal,
          focusTopic: plan.focusTopic,
          focusProgress: sessions.isEmpty ? 0 : doneCount / sessions.length,
        ),
      ),
    );
    await _repository.completeSession(day: session.day, task: session.task);
  }

  /// Toggles the simulation timer state: run, pause, or resume.
  ///
  /// When time ends the timer returns to two hours stopped, so the next press starts
  /// a new simulation from the beginning.
  void toggleSimulation() {
    if (state.simulationRunning) {
      _timer?.cancel();
      emit(state.copyWith(simulationRunning: false));
      return;
    }
    if (state.simulationRemaining <= Duration.zero) {
      emit(state.copyWith(simulationRemaining: simulationDuration));
    }
    emit(state.copyWith(simulationRunning: true));
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  /// Decreases the simulation timer by one second, stopping it at zero.
  ///
  /// Separate from the timer so counting can be tested without real waiting.
  void tick() {
    final next = state.simulationRemaining - const Duration(seconds: 1);
    if (next <= Duration.zero) {
      _timer?.cancel();
      emit(
        state.copyWith(
          simulationRemaining: Duration.zero,
          simulationRunning: false,
        ),
      );
      return;
    }
    emit(state.copyWith(simulationRemaining: next));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
