// كيانات بيانات لوحة التدريب (Dashboard).
//
// هذه الكلاسات تصف شكل البيانات التي تحتاجها شاشة «نظرة على تدريبك»
// كما في فريم Figma «04 Dashboard — Miron Amgad» فقط، من غير أي منطق
// عرض أو جلب بيانات؛ المستودع (Repository) هو من يملؤها، والشاشة ترسمها.

/// لقطة ملخّص تدريب المتدرّب في لحظة واحدة: أرقام الكروت العلوية،
/// وتوزيع المسائل المحلولة على الموضوعات، ونشاط الأسبوع، والجلسة القادمة.
class DashboardSnapshot {
  const DashboardSnapshot({
    required this.solved,
    required this.solvedDeltaPercent,
    required this.accuracy,
    required this.accuracyDeltaPercent,
    required this.fastestSeconds,
    required this.solutionStrength,
    required this.weeklyMinutes,
    required this.activity,
    required this.topics,
    required this.nextSessionDescription,
    required this.nextSessionWhen,
  });

  /// إجمالي المسائل المحلولة، وهو الرقم الضخم في الكارت الأبيض الطويل.
  final int solved;

  /// نسبة نمو المسائل المحلولة مقارنة بالفترة السابقة، وتظهر في شارة
  /// ليمونية بجانب الرقم الضخم بصيغة «+12%».
  final int solvedDeltaPercent;

  /// دقة الحلول بالنسبة المئوية، وتظهر في كارت «الدقة».
  final int accuracy;

  /// نسبة تحسّن الدقة مقارنة بالفترة السابقة، وتظهر في شارة «+10%».
  final int accuracyDeltaPercent;

  /// زمن أسرع حل بالثواني (قد يكون كسرًا مثل 0.42)، ويظهر في كارت
  /// «أسرع حل» بصيغة «0.42s».
  final double fastestSeconds;

  /// قوة الحل بالنسبة المئوية، وهي الرقم الأبيض الأول في كارت
  /// «تحليل الأداء» الأسود.
  final int solutionStrength;

  /// دقائق تدريب الأسبوع الحالي، وتُعرض بصيغة «7h 15m» في الكارت الأسود.
  final int weeklyMinutes;

  /// نشاط أيام الأسبوع الستة الأخيرة كنسب بين صفر وواحد، وترسمه
  /// الشاشة أعمدة في الكارت الأسود؛ أطول عمود ليموني والذي يليه لافندر.
  final List<double> activity;

  /// توزيع المسائل المحلولة على الموضوعات الرئيسية؛ أول ثلاثة موضوعات
  /// تُرسم دوائر متداخلة، وأول موضوعين لهما شريطا تقدم أسفل الكارت.
  final List<TopicProgress> topics;

  /// وصف الجلسة التدريبية القادمة في البانر الليموني أسفل الشاشة.
  final String nextSessionDescription;

  /// موعد الجلسة القادمة كما يظهر في الكبسولة البيضاء داخل البانر.
  final String nextSessionWhen;
}

/// تقدّم المتدرّب في موضوع واحد (مثل DP أو Graphs).
class TopicProgress {
  const TopicProgress({
    required this.name,
    required this.solvedCount,
    required this.percent,
  });

  /// اسم الموضوع بالإنجليزية كما هو متعارف عليه في مسائل ICPC.
  final String name;

  /// عدد المسائل المحلولة في هذا الموضوع، ويظهر داخل الدائرة الملوّنة.
  final int solvedCount;

  /// نسبة إتقان الموضوع، وتُستخدم في شريط التقدم أسفل كارت المسائل.
  final int percent;
}
