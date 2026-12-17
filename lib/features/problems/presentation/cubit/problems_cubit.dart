// يدير تحميل القائمة والبحث والفلاتر والترتيب في مكان واحد.
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/mock_problems_repository.dart';
import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';

enum ProblemsSort { newest, easiest, hardest }

class ProblemsState extends Equatable {
  const ProblemsState({this.problems = const [], this.query = '', this.topic, this.difficulty, this.progress, this.sort = ProblemsSort.newest, this.loading = false, this.error});
  final List<Problem> problems;
  final String query;
  final String? topic;
  final ProblemDifficulty? difficulty;
  final ProblemProgress? progress;
  final ProblemsSort sort;
  final bool loading;
  final String? error;

  List<Problem> get visible {
    final result = problems.where((p) => p.title.contains(query) && (topic == null || p.topic == topic) && (difficulty == null || p.difficulty == difficulty) && (progress == null || p.progress == progress)).toList();
    switch (sort) {
      case ProblemsSort.newest:
        result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case ProblemsSort.easiest:
        result.sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
      case ProblemsSort.hardest:
        result.sort((a, b) => b.difficulty.index.compareTo(a.difficulty.index));
    }
    return result;
  }

  ProblemsState copyWith({List<Problem>? problems, String? query, Object? topic = _unset, Object? difficulty = _unset, Object? progress = _unset, ProblemsSort? sort, bool? loading, Object? error = _unset}) => ProblemsState(
    problems: problems ?? this.problems, query: query ?? this.query,
    topic: identical(topic, _unset) ? this.topic : topic as String?,
    difficulty: identical(difficulty, _unset) ? this.difficulty : difficulty as ProblemDifficulty?,
    progress: identical(progress, _unset) ? this.progress : progress as ProblemProgress?,
    sort: sort ?? this.sort, loading: loading ?? this.loading,
    error: identical(error, _unset) ? this.error : error as String?,
  );
  static const Object _unset = Object();
  @override
  List<Object?> get props => [problems, query, topic, difficulty, progress, sort, loading, error];
}

class ProblemsCubit extends Cubit<ProblemsState> {
  ProblemsCubit([ProblemsRepository repository = const MockProblemsRepository()]) : _repository = repository, super(const ProblemsState()) { load(); }
  final ProblemsRepository _repository;
  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));
    try { emit(state.copyWith(problems: await _repository.getProblems(), loading: false)); }
    catch (_) { emit(state.copyWith(loading: false, error: 'تعذّر تحميل المسائل. حاول مرة أخرى.')); }
  }
  void search(String value) => emit(state.copyWith(query: value.trim()));
  void setTopic(String? value) => emit(state.copyWith(topic: value));
  void setDifficulty(ProblemDifficulty? value) => emit(state.copyWith(difficulty: value));
  void setProgress(ProblemProgress? value) => emit(state.copyWith(progress: value));
  void setSort(ProblemsSort value) => emit(state.copyWith(sort: value));
  void clearFilters() => emit(state.copyWith(query: '', topic: null, difficulty: null, progress: null));
}
