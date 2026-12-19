// كيانات بيانات شاشة تحليل الأداء (Analysis).
//
// تصف هذه الكلاسات شكل التقرير الذي ترسمه الشاشة كما في فريم Figma
// «05 Analysis — Miron Amgad»: أربعة كروت إحصائية صغيرة، وشبكة نشاط
// آخر 8 أسابيع، وأشرطة قوة الموضوعات، وبانر الخلاصة الأسود.
// التقرير يُبنى لفترة زمنية يختارها المتدرّب (أسبوع أو شهر أو الكل)،
// وأرقام فترة «شهر» هي أرقام الفريم نفسها.

import 'package:equatable/equatable.dart';

/// الفترة الزمنية التي يُحسب تقرير التحليل عنها.
enum AnalysisPeriod {
  /// آخر أسبوع.
  week,

  /// آخر شهر، وهي الفترة الافتراضية وأرقامها أرقام فريم Figma.
  month,

  /// كل محاولات المتدرّب منذ بدء التدريب.
  all,
}

/// قوة المتدرّب في موضوع واحد كما تظهر في أشرطة «قوتك حسب الموضوع».
class AnalysisTopic extends Equatable {
  const AnalysisTopic({required this.name, required this.score});

  /// اسم الموضوع بالإنجليزية كما هو متعارف عليه في مسائل ICPC.
  final String name;

  /// نسبة إتقان الموضوع من صفر إلى مئة، وهي طول الشريط ونسبته المعروضة.
  final int score;

  @override
  List<Object?> get props => [name, score];
}

/// تقرير تحليل الأداء الكامل لفترة واحدة، ويغذي كل كروت الشاشة.
class AnalysisReport extends Equatable {
  const AnalysisReport({
    required this.attemptsCount,
    required this.strongestTopic,
    required this.strongestScore,
    required this.averageMinutes,
    required this.averageAttempts,
    required this.acceptanceRate,
    required this.acceptanceDeltaPercent,
    required this.streakDays,
    required this.activityLevels,
    required this.topics,
    required this.summary,
  });

  /// عدد المحاولات التي بُني عليها التقرير، ويظهر في وصف الشاشة
  /// بصيغة «تقرير مبني على آخر 42 محاولة».
  final int attemptsCount;

  /// اسم أقوى موضوع عند المتدرّب، وهو قيمة كارت «أقوى موضوع».
  final String strongestTopic;

  /// نسبة إتقان أقوى موضوع، وتظهر في شارة الكارت الليمونية.
  final int strongestScore;

  /// متوسط زمن حل المسألة بالدقائق، ويظهر بصيغة «24m».
  final int averageMinutes;

  /// متوسط عدد المحاولات لكل مسألة (مثل 1.8).
  final double averageAttempts;

  /// نسبة قبول الحلول بالنسبة المئوية، وهي قيمة كارت «نسبة القبول».
  final int acceptanceRate;

  /// نسبة تحسّن القبول مقارنة بالفترة السابقة، وتظهر في شارة «+6%».
  final int acceptanceDeltaPercent;

  /// طول سلسلة أيام التدريب المتواصلة، وتظهر في كبسولة «سلسلة 12 يوم».
  final int streakDays;

  /// مستويات نشاط آخر 8 أسابيع لشبكة النقاط: 56 قيمة (8 أسابيع في
  /// 7 أيام) كل منها بين صفر وثلاثة، وكلما زاد المستوى اشتدّ لون
  /// النقطة اللافندر. الترتيب أسبوعًا بعد أسبوع من الأقدم إلى الأحدث.
  final List<int> activityLevels;

  /// قوة الموضوعات الخمسة بترتيب ظهور أشرطتها في الفريم.
  final List<AnalysisTopic> topics;

  /// نص الخلاصة في البانر الأسود أسفل الشاشة.
  final String summary;

  @override
  List<Object?> get props => [
        attemptsCount,
        strongestTopic,
        strongestScore,
        averageMinutes,
        averageAttempts,
        acceptanceRate,
        acceptanceDeltaPercent,
        streakDays,
        activityLevels,
        topics,
        summary,
      ];
}
