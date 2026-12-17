// تحميل نص المسألة وحفظ الخطوة النشطة في الشرح البصري.
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/mock_problem_statement_repository.dart';
import '../../domain/entities/problem_statement.dart';
import '../../domain/repositories/problem_statement_repository.dart';

class ProblemStatementState extends Equatable {
  const ProblemStatementState({this.statement, this.step = 0, this.loading = false, this.error});
  final ProblemStatement? statement;
  final int step;
  final bool loading;
  final String? error;
  ProblemStatementState copyWith({ProblemStatement? statement, int? step, bool? loading, String? error}) => ProblemStatementState(statement: statement ?? this.statement, step: step ?? this.step, loading: loading ?? this.loading, error: error);
  @override
  List<Object?> get props => [statement, step, loading, error];
}

class ProblemStatementCubit extends Cubit<ProblemStatementState> {
  ProblemStatementCubit([ProblemStatementRepository repository = const MockProblemStatementRepository()]) : _repository = repository, super(const ProblemStatementState()) { load(); }
  final ProblemStatementRepository _repository;
  Future<void> load() async {
    emit(const ProblemStatementState(loading: true));
    try { emit(ProblemStatementState(statement: await _repository.getStatement('shortest-path'))); }
    catch (_) { emit(const ProblemStatementState(error: 'ماقدرناش نحمّل نص المسألة.')) ; }
  }
  void next() { final count = state.statement?.steps.length ?? 1; if (state.step < count - 1) emit(state.copyWith(step: state.step + 1)); }
  void previous() { if (state.step > 0) emit(state.copyWith(step: state.step - 1)); }
}
