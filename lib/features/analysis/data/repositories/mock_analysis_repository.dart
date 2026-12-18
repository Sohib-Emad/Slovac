import '../../domain/entities/analysis_report.dart';
import '../../domain/repositories/analysis_repository.dart';

/// بيانات تدريب تجريبية واقعية إلى حين توصيل مصدر التحكيم الحقيقي.
class MockAnalysisRepository implements AnalysisRepository {
  const MockAnalysisRepository();

  @override
  Future<AnalysisReport> loadReport(AnalysisPeriod period) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final now = DateTime.now();
    final allAttempts = <AnalysisAttempt>[
      _attempt(
        now,
        1,
        'أقصر طريقين',
        'CF 20C',
        'WA',
        41,
        3,
        ['Dijkstra', 'Graphs'],
      ),
      _attempt(
        now,
        2,
        'تقسيم المصفوفة',
        'CF 1741C',
        'AC',
        26,
        1,
        ['Prefix Sum'],
      ),
      _attempt(now, 4, 'لعبة الأرقام', 'CF 455A', 'TLE', 58, 4, ['DP', 'Math']),
      _attempt(
        now,
        6,
        'أقصر مسار في شبكة',
        'CF 545E',
        'AC',
        31,
        2,
        ['BFS', 'Graphs'],
      ),
      _attempt(
        now,
        9,
        'مجموع المقاطع',
        'CF 1676E',
        'AC',
        19,
        1,
        ['Binary Search', 'Prefix Sum'],
      ),
      _attempt(
        now,
        13,
        'اختيار المهام',
        'CF 1132B',
        'AC',
        24,
        2,
        ['Greedy', 'Sorting'],
      ),
      _attempt(
        now,
        18,
        'مسارات المتاهة',
        'CF 1607F',
        'WA',
        47,
        3,
        ['DFS', 'Graphs'],
      ),
      _attempt(
        now,
        24,
        'سلسلة متزايدة',
        'CF 977F',
        'AC',
        34,
        2,
        ['DP', 'Hashing'],
      ),
      _attempt(
        now,
        38,
        'نقاط على خط',
        'CF 851B',
        'AC',
        17,
        1,
        ['Math', 'Geometry'],
      ),
      _attempt(
        now,
        61,
        'بوابة المدينة',
        'CF 601A',
        'AC',
        29,
        2,
        ['BFS', 'Graphs'],
      ),
    ];
    final days = switch (period) {
      AnalysisPeriod.week => 7,
      AnalysisPeriod.month => 30,
      AnalysisPeriod.all => 90,
    };
    final attempts =
        allAttempts.where((a) => now.difference(a.date).inDays < days).toList();
    final scale = switch (period) {
      AnalysisPeriod.week => .42,
      AnalysisPeriod.month => .72,
      AnalysisPeriod.all => 1.0
    };
    final strengths = <AnalysisTopic>[
      AnalysisTopic(
        name: 'Binary Search',
        score: 86,
        problems: (14 * scale).ceil(),
      ),
      AnalysisTopic(name: 'Greedy', score: 78, problems: (18 * scale).ceil()),
      AnalysisTopic(
        name: 'Two Pointers',
        score: 74,
        problems: (12 * scale).ceil(),
      ),
    ];
    final weaknesses = <AnalysisTopic>[
      AnalysisTopic(name: 'DP', score: 41, problems: (11 * scale).ceil()),
      AnalysisTopic(
        name: 'Segment Tree',
        score: 48,
        problems: (8 * scale).ceil(),
      ),
      AnalysisTopic(name: 'Graphs', score: 63, problems: (20 * scale).ceil()),
    ];
    final allTrend = <AnalysisPoint>[
      const AnalysisPoint(label: 'أسبوع ١', accuracy: 52, minutes: 52),
      const AnalysisPoint(label: 'أسبوع ٢', accuracy: 58, minutes: 48),
      const AnalysisPoint(label: 'أسبوع ٣', accuracy: 57, minutes: 49),
      const AnalysisPoint(label: 'أسبوع ٤', accuracy: 63, minutes: 43),
      const AnalysisPoint(label: 'أسبوع ٥', accuracy: 66, minutes: 39),
      const AnalysisPoint(label: 'أسبوع ٦', accuracy: 64, minutes: 36),
      const AnalysisPoint(label: 'أسبوع ٧', accuracy: 68, minutes: 34),
      const AnalysisPoint(label: 'أسبوع ٨', accuracy: 72, minutes: 31),
    ];
    final trend = period == AnalysisPeriod.week
        ? allTrend.sublist(4)
        : period == AnalysisPeriod.month
            ? allTrend.sublist(2)
            : allTrend;
    return AnalysisReport(
      problems: period == AnalysisPeriod.week
          ? 12
          : period == AnalysisPeriod.month
              ? 47
              : 148,
      accuracy: period == AnalysisPeriod.week
          ? 72
          : period == AnalysisPeriod.month
              ? 68
              : 66,
      averageMinutes: period == AnalysisPeriod.week ? 29 : 34,
      weakestTopic: 'DP',
      strengths: strengths,
      weaknesses: weaknesses,
      trend: trend,
      attempts: attempts,
      verdictCounts: period == AnalysisPeriod.week
          ? const {'AC': 7, 'WA': 3, 'TLE': 2}
          : period == AnalysisPeriod.month
              ? const {'AC': 32, 'WA': 10, 'TLE': 5}
              : const {'AC': 101, 'WA': 31, 'TLE': 16},
    );
  }

  AnalysisAttempt _attempt(
    DateTime now,
    int daysAgo,
    String title,
    String code,
    String verdict,
    int minutes,
    int submissions,
    List<String> topics,
  ) =>
      AnalysisAttempt(
        title: title,
        code: code,
        verdict: verdict,
        minutes: minutes,
        submissions: submissions,
        topics: topics,
        date: now.subtract(Duration(days: daysAgo)),
      );
}
