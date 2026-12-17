import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/mock_training_repository.dart';
import '../../domain/entities/training_data.dart';
import '../../domain/repositories/training_repository.dart';

class TrainingState extends Equatable {
  const TrainingState({this.level = '?????', this.weeklyHours = 8, this.days = 4, this.sessions = const [], this.problems = const [], this.loading = false, this.error});
  final String level;
  final int weeklyHours;
  final int days;
  final List<TrainingSession> sessions;
  final List<TrainingProblem> problems;
  final bool loading;
  final String? error;
  TrainingState copyWith({String? level, int? weeklyHours, int? days, List<TrainingSession>? sessions, List<TrainingProblem>? problems, bool? loading, String? error, bool clearError = false}) => TrainingState(level: level ?? this.level, weeklyHours: weeklyHours ?? this.weeklyHours, days: days ?? this.days, sessions: sessions ?? this.sessions, problems: problems ?? this.problems, loading: loading ?? this.loading, error: clearError ? null : error ?? this.error);
  @override
  List<Object?> get props => [level, weeklyHours, days, sessions, problems, loading, error];
}

class TrainingCubit extends Cubit<TrainingState> {
  TrainingCubit({TrainingRepository repository = const MockTrainingRepository()}) : _repository = repository, super(const TrainingState());
  final TrainingRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final values = await Future.wait([_repository.loadSessions(), _repository.loadProblems()]);
      emit(state.copyWith(sessions: values[0] as List<TrainingSession>, problems: values[1] as List<TrainingProblem>, loading: false));
    } catch (_) {
      emit(state.copyWith(loading: false, error: '???? ????? ??? ???????. ???? ??? ????.'));
    }
  }
  void setLevel(String value) => emit(state.copyWith(level: value));
  void setWeeklyHours(int value) => emit(state.copyWith(weeklyHours: value.clamp(2, 20).toInt()));
  void setDays(int value) => emit(state.copyWith(days: value.clamp(3, 6).toInt()));
}
