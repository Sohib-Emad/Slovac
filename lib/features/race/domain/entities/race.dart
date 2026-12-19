// كيانات بيانات سباق الشبح (Race).
//
// تصف هذه الكلاسات شكل بيانات الشاشة كما في فريم Figma
// «06 Race — Miron Amgad»: خمس مسائل بأكوادها وموضوعاتها، ومستوى
// صعوبة الشبح، ومراحل السباق، وتقرير ما بعد السباق.

import 'package:equatable/equatable.dart';

/// مستوى سرعة شبح الذكاء الاصطناعي الذي يختاره المتدرّب قبل البدء.
enum RaceDifficulty {
  /// شبح بطيء يناسب أول تجربة.
  easy,

  /// شبح بنفس مستوى المتدرّب تقريبًا، وهو الاختيار الافتراضي.
  medium,

  /// شبح سريع لمن يريد تحديًا أصعب.
  fast,
}

/// مرحلة السباق الحالية، وبها تقرر الشاشة ما تعرضه في الكارت الأسود.
enum RacePhase {
  /// قبل البدء: تعرض الشاشة حالة الفريم الافتراضية واختيار الصعوبة.
  ready,

  /// عدّ تنازلي قصير (3، 2، 1) قبل انطلاق السباق.
  countdown,

  /// السباق جارٍ: العداد والشريطان يتحركان كل ثانية.
  running,

  /// انتهى السباق وتقريره جاهز في كارت «تقرير السباق».
  finished,
}

/// مسألة واحدة من مسائل السباق الخمس.
class RaceProblem extends Equatable {
  const RaceProblem({
    required this.code,
    required this.title,
    required this.topic,
    required this.points,
  });

  /// كود المسألة كما في الفريم (مثل 1730C).
  final String code;

  /// عنوان المسألة بالعربية.
  final String title;

  /// موضوع المسألة (مثل DP أو Graphs)، ويظهر في قائمة المسائل
  /// وفي سطر «المسألة الحالية» أسفل الكارت الأسود.
  final String topic;

  /// نقاط المسألة عند حلها، وتُجمع في نقاط اللاعب والشبح.
  final int points;

  @override
  List<Object?> get props => [code, title, topic, points];
}

/// نتيجة المتدرّب في مسألة واحدة داخل تقرير ما بعد السباق.
class RaceProblemResult extends Equatable {
  const RaceProblemResult({
    required this.problem,
    required this.seconds,
    required this.solved,
  });

  /// المسألة التي تخصها هذه النتيجة.
  final RaceProblem problem;

  /// زمن حل المسألة بالثواني، ويُستخدم في حساب متوسط أول حل.
  final int seconds;

  /// هل حُلّت المسألة فعلًا قبل نهاية السباق؟
  final bool solved;

  @override
  List<Object?> get props => [problem, seconds, solved];
}

/// تقرير ما بعد السباق: زمنا اللاعب والشبح ونقاطهما ونتيجة كل مسألة.
class RaceReport extends Equatable {
  const RaceReport({
    required this.playerSeconds,
    required this.ghostSeconds,
    required this.results,
    required this.playerPoints,
    required this.ghostPoints,
  });

  /// زمن اللاعب الكلي في السباق بالثواني (زمن المحاكاة).
  final int playerSeconds;

  /// زمن الشبح الكلي بالثواني.
  final int ghostSeconds;

  /// نتيجة كل مسألة من مسائل السباق بالترتيب.
  final List<RaceProblemResult> results;

  /// مجموع نقاط مسائل اللاعب المحلولة.
  final int playerPoints;

  /// مجموع نقاط مسائل الشبح المحلولة.
  final int ghostPoints;

  /// هل كسب اللاعب؟ بالنقاط أولًا، وعند التعادل بالأسرع زمنًا.
  bool get playerWon =>
      playerPoints > ghostPoints ||
      (playerPoints == ghostPoints && playerSeconds <= ghostSeconds);

  /// عدد مسائل اللاعب المحلولة في التقرير.
  int get playerSolvedCount => results.where((r) => r.solved).length;

  /// متوسط زمن أول حل بالدقائق، ويظهر في سطر من تقرير السباق.
  /// يرجع صفرًا إن لم تُحل أي مسألة.
  int get averageFirstSolveMinutes {
    final solved = results.where((r) => r.solved).toList();
    if (solved.isEmpty) return 0;
    final totalSeconds = solved.fold(0, (sum, r) => sum + r.seconds);
    return (totalSeconds / solved.length / 60).round();
  }

  @override
  List<Object?> get props =>
      [playerSeconds, ghostSeconds, results, playerPoints, ghostPoints];
}
