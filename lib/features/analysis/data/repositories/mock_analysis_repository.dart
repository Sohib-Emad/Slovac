// مستودع بيانات تجريبي لتقرير تحليل الأداء.
//
// يرجع تقريرًا لكل فترة زمنية (أسبوع أو شهر أو الكل)، وأرقام فترة
// «شهر» هي أرقام فريم Figma «05 Analysis — Miron Amgad» نفسها حتى
// تظهر الشاشة مطابقة للتصميم افتراضيًّا، بينما تختلف أرقام الفترتين
// الأخريين اختلافًا واقعيًّا حتى يعمل محدد الفترة فعليًّا.
// سيحلّ مصدر المحاولات الحقيقي محل هذا الكلاس لاحقًا بنفس العقد.

import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';

/// تنفيذ تجريبي لعقد [AnalysisRepository] بتقارير ثابتة لكل فترة.
class MockAnalysisRepository implements AnalysisRepository {
  const MockAnalysisRepository();

  @override
  Future<AnalysisReport> loadReport(AnalysisPeriod period) async {
    // تأخير قصير يحاكي زمن حساب التقرير، حتى تظهر حالة التحميل
    // في الشاشة كما ستظهر مع مصدر البيانات الحقيقي.
    await Future<void>.delayed(const Duration(milliseconds: 180));

    // شبكة نشاط آخر 8 أسابيع وسلسلة الأيام ثابتتان مهما كانت فترة
    // التقرير، لأنهما يصفان نافذة زمنية ثابتة لا فترة التقرير نفسها.
    // المستويات من صفر (لا تدريب) إلى ثلاثة (تدريب مكثف)، وتشتدّ
    // تدريجيًّا في الأسابيع الأحدث كما يليق بسلسلة متواصلة.
    const activityLevels = <int>[
      0, 1, 0, 1, 2, 0, 1, // الأسبوع الأقدم
      1, 0, 2, 1, 0, 2, 1,
      1, 2, 1, 2, 3, 1, 0,
      2, 1, 3, 2, 1, 2, 2,
      1, 3, 2, 2, 3, 1, 2,
      2, 3, 1, 3, 2, 3, 2,
      3, 2, 3, 2, 3, 3, 1,
      2, 3, 3, 3, 2, 3, 3, // الأسبوع الحالي
    ];

    return switch (period) {
      // تقرير الأسبوع: محاولات أقل وأرقام أحدث قليلًا من الشهر.
      AnalysisPeriod.week => const AnalysisReport(
          attemptsCount: 14,
          strongestTopic: 'DP',
          strongestScore: 82,
          averageMinutes: 27,
          averageAttempts: 2.1,
          acceptanceRate: 64,
          acceptanceDeltaPercent: 3,
          streakDays: 12,
          activityLevels: activityLevels,
          topics: [
            AnalysisTopic(name: 'DP', score: 82),
            AnalysisTopic(name: 'Greedy', score: 71),
            AnalysisTopic(name: 'Graphs', score: 54),
            AnalysisTopic(name: 'Math', score: 43),
            AnalysisTopic(name: 'Strings', score: 35),
          ],
          summary:
              'أسبوعك الأخير ثابت في DP، وGraphs لسه أبطأ موضوع عندك — خصوصاً BFS على الشبكات. الخطة الجاية مركزة هناك',
        ),
      // تقرير الشهر: أرقام فريم Figma حرفيًّا، وهي العرض الافتراضي.
      AnalysisPeriod.month => const AnalysisReport(
          attemptsCount: 42,
          strongestTopic: 'DP',
          strongestScore: 86,
          averageMinutes: 24,
          averageAttempts: 1.8,
          acceptanceRate: 68,
          acceptanceDeltaPercent: 6,
          streakDays: 12,
          activityLevels: activityLevels,
          topics: [
            AnalysisTopic(name: 'DP', score: 86),
            AnalysisTopic(name: 'Greedy', score: 74),
            AnalysisTopic(name: 'Graphs', score: 58),
            AnalysisTopic(name: 'Math', score: 46),
            AnalysisTopic(name: 'Strings', score: 38),
          ],
          summary:
              'أنت قوي في DP، وأكبر فرصة تحسين هي Graphs — خصوصاً BFS على الشبكات. الخطة الجاية مركزة هناك',
        ),
      // تقرير كل المحاولات: صورة أوسع بأرقام أهدأ من أرقام الشهر.
      AnalysisPeriod.all => const AnalysisReport(
          attemptsCount: 186,
          strongestTopic: 'DP',
          strongestScore: 84,
          averageMinutes: 26,
          averageAttempts: 1.9,
          acceptanceRate: 66,
          acceptanceDeltaPercent: 4,
          streakDays: 12,
          activityLevels: activityLevels,
          topics: [
            AnalysisTopic(name: 'DP', score: 84),
            AnalysisTopic(name: 'Greedy', score: 72),
            AnalysisTopic(name: 'Graphs', score: 56),
            AnalysisTopic(name: 'Math', score: 45),
            AnalysisTopic(name: 'Strings', score: 37),
          ],
          summary:
              'من أول ما بدأت وأنت قوي في DP، وأكبر فرصة تحسين هي Graphs — خصوصاً BFS على الشبكات. الخطة الجاية مركزة هناك',
        ),
    };
  }
}
