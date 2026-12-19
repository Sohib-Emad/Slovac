// عقد مصدر بيانات تقرير تحليل الأداء.
//
// الشاشة والـ Cubit يتعاملان مع هذه الواجهة فقط، فلا يعرفان إن كان
// التقرير محسوبًا من بيانات تجريبية أم من سجل محاولات حقيقي لاحقًا.

import '../entities/analysis_report.dart';

/// مصدر تقرير التحليل: يبني التقرير عن الفترة الزمنية المطلوبة.
abstract class AnalysisRepository {
  /// يجلب تقرير تحليل الأداء عن [period] (أسبوع أو شهر أو الكل).
  Future<AnalysisReport> loadReport(AnalysisPeriod period);
}
