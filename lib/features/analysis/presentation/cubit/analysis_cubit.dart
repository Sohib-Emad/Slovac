import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/mock_analysis_repository.dart';
import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';

class AnalysisState extends Equatable {
  const AnalysisState({
    this.loading = false,
    this.period = AnalysisPeriod.month,
    this.report,
    this.error,
  });
  final bool loading;
  final AnalysisPeriod period;
  final AnalysisReport? report;
  final String? error;
  @override
  List<Object?> get props => [loading, period, report, error];
}

/// ينسق تحميل التقرير وتغيير الفترة من خلال عقد المستودع.
class AnalysisCubit extends Cubit<AnalysisState> {
  AnalysisCubit({
    AnalysisRepository repository = const MockAnalysisRepository(),
  })  : _repository = repository,
        super(const AnalysisState(loading: true)) {
    load();
  }
  final AnalysisRepository _repository;

  Future<void> load([AnalysisPeriod? period]) async {
    final selected = period ?? state.period;
    emit(AnalysisState(loading: true, period: selected, report: state.report));
    try {
      emit(
        AnalysisState(
          period: selected,
          report: await _repository.loadReport(selected),
        ),
      );
    } catch (_) {
      emit(
        AnalysisState(
          period: selected,
          report: state.report,
          error: 'تعذّر تحميل التحليل. حاول مرة أخرى.',
        ),
      );
    }
  }

  void setPeriod(AnalysisPeriod period) => load(period);
}
