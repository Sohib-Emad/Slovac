// State management for the performance-analysis screen (Analysis) in the Cubit pattern.
//
// The Cubit loads the default period's report (month) when created, and when the
// period changes from the screen's period selector it reloads with the new report
// while keeping the previous report visible until the new one arrives, so the screen does not flash
// or empty during the switch.

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_analysis_repository.dart';
import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';

/// Analysis screen state at a given moment: the chosen period, whether loading
/// is in progress, the report ready for display, and the error message if one occurred.
class AnalysisState extends Equatable {
  const AnalysisState({
    this.loading = false,
    this.period = AnalysisPeriod.month,
    this.report,
    this.error,
  });

  /// Is a report loading right now? On first load the screen shows an indicator,
  /// and when switching periods the previous report stays visible until the new one arrives.
  final bool loading;

  /// Time period currently chosen in the period selector.
  final AnalysisPeriod period;

  /// Report ready for display, or null before the first report arrives.
  final AnalysisReport? report;

  /// Error message when loading fails, or null if no error occurred.
  final String? error;

  @override
  List<Object?> get props => [loading, period, report, error];
}

/// Coordinates loading the analysis report and changing the period through the repository contract.
class AnalysisCubit extends Cubit<AnalysisState> {
  AnalysisCubit({
    AnalysisRepository repository = const SupabaseAnalysisRepository(),
  })  : _repository = repository,
        super(const AnalysisState(loading: true)) {
    // Start loading the default period's report (month) as soon as the screen opens.
    load();
  }

  /// Report data source (mock currently, real later with the same contract).
  final AnalysisRepository _repository;

  /// Loads the report for [period], or the current period's report if none is passed.
  ///
  /// While loading, the previous report stays in the state so the screen does not empty,
  /// and on failure it stays visible with an error message.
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
      // A load failure does not erase the visible report; only an error message is shown.
      emit(
        AnalysisState(
          period: selected,
          report: state.report,
          error: 'تعذّر تحميل التحليل. حاول مرة أخرى.',
        ),
      );
    }
  }

  /// Switches the report period and reloads it; this is what the period selector calls.
  void setPeriod(AnalysisPeriod period) => load(period);
}
