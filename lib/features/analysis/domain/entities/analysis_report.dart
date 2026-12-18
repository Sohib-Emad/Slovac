import 'package:equatable/equatable.dart';

/// مدة التقرير التي يختارها المتدرّب.
enum AnalysisPeriod { week, month, all }

/// نقطة واحدة على مخطط التغيّر بمرور الوقت.
class AnalysisPoint extends Equatable {
  const AnalysisPoint({
    required this.label,
    required this.accuracy,
    required this.minutes,
  });
  final String label;
  final int accuracy;
  final double minutes;
  @override
  List<Object?> get props => [label, accuracy, minutes];
}

/// مستوى الإتقان وعدد المسائل المقاسة لكل موضوع.
class AnalysisTopic extends Equatable {
  const AnalysisTopic({
    required this.name,
    required this.score,
    required this.problems,
  });
  final String name;
  final int score;
  final int problems;
  @override
  List<Object?> get props => [name, score, problems];
}

/// محاولة واحدة بكل ما يلزم لعرضها في سجل الأداء.
class AnalysisAttempt extends Equatable {
  const AnalysisAttempt({
    required this.title,
    required this.code,
    required this.verdict,
    required this.minutes,
    required this.submissions,
    required this.topics,
    required this.date,
  });
  final String title;
  final String code;
  final String verdict;
  final int minutes;
  final int submissions;
  final List<String> topics;
  final DateTime date;
  @override
  List<Object?> get props =>
      [title, code, verdict, minutes, submissions, topics, date];
}

/// التقرير الكامل الذي يغذي شاشة التحليل.
class AnalysisReport extends Equatable {
  const AnalysisReport({
    required this.problems,
    required this.accuracy,
    required this.averageMinutes,
    required this.weakestTopic,
    required this.strengths,
    required this.weaknesses,
    required this.trend,
    required this.attempts,
    required this.verdictCounts,
  });
  final int problems;
  final int accuracy;
  final int averageMinutes;
  final String weakestTopic;
  final List<AnalysisTopic> strengths;
  final List<AnalysisTopic> weaknesses;
  final List<AnalysisPoint> trend;
  final List<AnalysisAttempt> attempts;
  final Map<String, int> verdictCounts;
  @override
  List<Object?> get props => [
        problems,
        accuracy,
        averageMinutes,
        weakestTopic,
        strengths,
        weaknesses,
        trend,
        attempts,
        verdictCounts,
      ];
}
