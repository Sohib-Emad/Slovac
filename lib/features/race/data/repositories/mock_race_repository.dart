// محاكاة سباق الشبح المحلية: سرعة الشبح وبناء تقرير النهاية.
//
// المسائل الخمس بأكواد فريم Figma «06 Race — Miron Amgad» وعناوينها
// ومواضيعها كما هي في جدول problems، وسرعة الشبح تختلف بحسب
// مستوى الصعوبة، وتقرير النهاية يُبنى من عدد المسائل المحلولة
// فعليًّا عند لحظة انتهاء السباق. يُستخدم أيضًا في التيستات.

import '../../domain/entities/race.dart';
import '../../domain/repositories/race_repository.dart';

/// تنفيذ تجريبي لعقد [RaceRepository] بمحاكاة محلية للشبح.
class MockRaceRepository implements RaceRepository {
  const MockRaceRepository();

  /// مسائل السباق الخمس بأكواد الفريم وموضوعاتها، وبنقاط متدرجة
  /// مع صعوبة كل مسألة.
  @override
  List<RaceProblem> get problems => const [
        RaceProblem(
          code: '1730C',
          title: 'أكبر مجموع من غير تجاور',
          topic: 'DP',
          points: 500,
        ),
        RaceProblem(
          code: '1846E',
          title: 'اختيار الأنشطة',
          topic: 'Greedy',
          points: 1000,
        ),
        RaceProblem(
          code: '1791F',
          title: 'مكونات متصلة',
          topic: 'Graphs',
          points: 1000,
        ),
        RaceProblem(
          code: '1705E',
          title: 'أقصر دورة',
          topic: 'Graphs',
          points: 1500,
        ),
        RaceProblem(
          code: '1741B',
          title: 'تقسيم المصفوفة',
          topic: 'Math',
          points: 1500,
        ),
      ];

  /// المحاكاة المحلية لا تجلب شيئًا؛ ترجع تعريفها كما هو.
  @override
  Future<List<RaceProblem>> loadProblems() async => problems;

  /// سرعة تقدّم الشبح في الثانية كنسبة من طول المسار: الأسرع مستوى
  /// ينهي المسار في نحو 37 ثانية محاكاة، والأبطأ في نحو 63 ثانية.
  @override
  double ghostSpeed(RaceDifficulty difficulty) => switch (difficulty) {
        RaceDifficulty.easy => .016,
        RaceDifficulty.medium => .021,
        RaceDifficulty.fast => .027,
      };

  @override
  RaceReport buildReport({
    required int playerSeconds,
    required int ghostSeconds,
    required RaceDifficulty difficulty,
    required int playerSolved,
    required int ghostSolved,
  }) {
    // تقييد العددين بحدود قائمة المسائل احتياطًا لأي قيم شاذة.
    final solved = playerSolved.clamp(0, problems.length);
    final ghost = ghostSolved.clamp(0, problems.length);

    // أزمنة حل واقعية بالدقائق لكل مسألة، تزيد مع الصعوبة المختارة،
    // ومتوسط أول حل منها يقارب 18 دقيقة كما في تقرير الفريم.
    const solveMinutes = [14, 18, 22, 26, 30];

    return RaceReport(
      playerSeconds: playerSeconds,
      ghostSeconds: ghostSeconds,
      // النقاط مجموع نقاط المسائل المحلولة لكل طرف.
      playerPoints:
          problems.take(solved).fold(0, (sum, item) => sum + item.points),
      ghostPoints:
          problems.take(ghost).fold(0, (sum, item) => sum + item.points),
      results: [
        for (var i = 0; i < problems.length; i++)
          RaceProblemResult(
            problem: problems[i],
            seconds: (solveMinutes[i] + difficulty.index * 2) * 60,
            solved: i < solved,
          ),
      ],
    );
  }

  /// المحاكاة التجريبية لا تسجّل شيئًا في أي قاعدة بيانات.
  @override
  Future<void> recordStart(RaceDifficulty difficulty) async {}

  @override
  Future<void> recordFinish(
    RaceReport report,
    RaceDifficulty difficulty,
  ) async {}
}
