// Contract for the performance-analysis report data source.
//
// The screen and the Cubit deal only with this interface, so they do not know whether the
// report is computed from mock data or from a real attempts record later.

import '../entities/analysis_report.dart';

/// Analysis report source: builds the report for the requested time period.
abstract class AnalysisRepository {
  /// Fetches the performance-analysis report for [period] (week, month, or all).
  Future<AnalysisReport> loadReport(AnalysisPeriod period);
}
