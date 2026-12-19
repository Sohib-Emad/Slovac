// عقد مصدر بيانات سباق الشبح.
//
// الشاشة والـ Cubit يتعاملان مع هذه الواجهة فقط، فلا يعرفان إن كان
// الشبح محاكاة محلية أم خدمة حقيقية لاحقًا؛ يكفي استبدال التنفيذ.

import '../entities/race.dart';

/// مصدر بيانات السباق: المسائل، وسرعة الشبح، وبناء تقرير النهاية.
abstract class RaceRepository {
  /// مسائل السباق الخمس بترتيب ظهورها في قائمة «مسائل السباق»:
  /// تعريف السباق المحلي (الأكواد والنقاط) قبل تحميل عناوينها
  /// ومواضيعها الحقيقية من قاعدة البيانات.
  List<RaceProblem> get problems;

  /// يجلب عناوين مسائل السباق ومواضيعها من جدول problems،
  /// ويرجع التعريف المحلي نفسه عند تعذّر الجلب.
  Future<List<RaceProblem>> loadProblems();

  /// مقدار تقدّم الشبح في الثانية الواحدة (نسبة من طول المسار)
  /// بحسب مستوى الصعوبة المختار.
  double ghostSpeed(RaceDifficulty difficulty);

  /// يبني تقرير ما بعد السباق من زمني اللاعب والشبح وعدد المسائل
  /// التي حلّها كل منهما فعليًّا عند لحظة الانتهاء.
  RaceReport buildReport({
    required int playerSeconds,
    required int ghostSeconds,
    required RaceDifficulty difficulty,
    required int playerSolved,
    required int ghostSolved,
  });

  /// يسجّل بدء سباق جديد في قاعدة البيانات عند توفر جلسة.
  Future<void> recordStart(RaceDifficulty difficulty);

  /// يسجّل إنهاء السباق ونتيجته وتقريره في قاعدة البيانات.
  Future<void> recordFinish(RaceReport report, RaceDifficulty difficulty);
}
