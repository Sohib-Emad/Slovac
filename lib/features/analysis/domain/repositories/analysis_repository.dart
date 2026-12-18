import '../entities/analysis_report.dart';

/// عقد تحميل تقرير التحليل لفترة زمنية محددة.
abstract class AnalysisRepository {
  Future<AnalysisReport> loadReport(AnalysisPeriod period);
}
