// إدارة حالة سباق الشبح (Race) بنمط Cubit.
//
// الـ Cubit يدير مراحل السباق الأربع: الاستعداد، والعد التنازلي،
// والجري، والانتهاء. الحالة الافتراضية عند فتح الشاشة هي حالة
// فريم Figma «06 Race — Miron Amgad» نفسها (عداد 04:12:38، وأنت
// في المسألة 3 من 5، والشبح في 2 من 5)، وعند الضغط على «ابدأ
// السباق» تبدأ محاكاة حقيقية: عدّ تنازلي، ثم تقدّم اللاعب والشبح
// على الشريطين كل ثانية حتى ينتهي السباق أو ينهيه المستخدم،
// فيُبنى التقرير من النتيجة الفعلية.

import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_race_repository.dart';
import '../../domain/entities/race.dart';
import '../../domain/repositories/race_repository.dart';

/// حالة سباق الشبح في لحظة معينة: المرحلة، والصعوبة، والعداد،
/// وتقدّم اللاعب والشبح، والتقرير بعد الانتهاء.
class RaceState extends Equatable {
  const RaceState({
    this.phase = RacePhase.ready,
    this.difficulty = RaceDifficulty.medium,
    this.countdown = 3,
    this.seconds = 0,
    this.remainingSeconds = showcaseRemainingSeconds,
    this.playerProgress = 0.52,
    this.ghostProgress = 0.36,
    this.playerSolved = 2,
    this.ghostSolved = 1,
    this.playerPoints = 1500,
    this.ghostPoints = 500,
    this.report,
  });

  /// الوقت المتبقي المعروض في الحالة الافتراضية كما في الفريم:
  /// 04:12:38، أي 4 ساعات و12 دقيقة و38 ثانية.
  static const showcaseRemainingSeconds = 4 * 3600 + 12 * 60 + 38;

  /// مدة السباق عند بدئه فعليًّا: ساعتان كما في محاكاة المسابقة،
  /// وتنقص في المحاكاة بمعدل أسرع من الزمن الحقيقي حتى ينتهي
  /// السباق التجريبي في أقل من دقيقة.
  static const raceDurationSeconds = 2 * 3600;

  /// مرحلة السباق الحالية.
  final RacePhase phase;

  /// مستوى سرعة الشبح المختار.
  final RaceDifficulty difficulty;

  /// رقم العد التنازلي الحالي قبل الانطلاق (3 ثم 2 ثم 1).
  final int countdown;

  /// ثواني المحاكاة المنقضية منذ انطلاق السباق.
  final int seconds;

  /// الوقت المتبقي المعروض في العداد الضخم بصيغة «04:12:38».
  final int remainingSeconds;

  /// تقدّم اللاعب على شريط السباق كنسبة بين صفر وواحد.
  final double playerProgress;

  /// تقدّم الشبح على شريط السباق كنسبة بين صفر وواحد.
  final double ghostProgress;

  /// عدد مسائل اللاعب المحلولة، وبه تُبنى حالات قائمة المسائل.
  final int playerSolved;

  /// عدد مسائل الشبح المحلولة.
  final int ghostSolved;

  /// نقاط اللاعب من مسائلته المحلولة.
  final int playerPoints;

  /// نقاط الشبح من مسائلته المحلولة.
  final int ghostPoints;

  /// تقرير ما بعد السباق، أو null قبل انتهاء أي سباق.
  final RaceReport? report;

  /// رقم المسألة الحالية للاعب من 1 إلى 5 كما يظهر في «أنت 3 / 5»:
  /// هي المسألة التي يعمل عليها الآن، أي المحلولة زائد واحد بحد أقصى.
  int get playerProblem => math.min(playerSolved + 1, 5);

  /// رقم مسألة الشبح الحالية كما يظهر في «الشبح 2 / 5».
  int get ghostProblem => math.min(ghostSolved + 1, 5);

  /// فهرس المسألة الحالية في القائمة (من صفر)، وهو المحلولة نفسها
  /// بحد أقصى آخر مسألة، وبه تُلوَّن شارة «جارية».
  int get currentProblemIndex => math.min(playerSolved, 4);

  @override
  List<Object?> get props => [
        phase,
        difficulty,
        countdown,
        seconds,
        remainingSeconds,
        playerProgress,
        ghostProgress,
        playerSolved,
        ghostSolved,
        playerPoints,
        ghostPoints,
        report,
      ];

  /// نسخة معدّلة من الحالة. تمرير [clearReport] بقيمة true يصفّر
  /// التقرير صراحة، لأن تمرير report بقيمة null وحده لا يميّز بين
  /// «أبقِ التقرير الحالي» و«امسحه»، فكان التقرير القديم يبقى
  /// ظاهرًا عند إعادة بدء السباق.
  RaceState copyWith({
    RacePhase? phase,
    RaceDifficulty? difficulty,
    int? countdown,
    int? seconds,
    int? remainingSeconds,
    double? playerProgress,
    double? ghostProgress,
    int? playerSolved,
    int? ghostSolved,
    int? playerPoints,
    int? ghostPoints,
    RaceReport? report,
    bool clearReport = false,
  }) =>
      RaceState(
        phase: phase ?? this.phase,
        difficulty: difficulty ?? this.difficulty,
        countdown: countdown ?? this.countdown,
        seconds: seconds ?? this.seconds,
        remainingSeconds: remainingSeconds ?? this.remainingSeconds,
        playerProgress: playerProgress ?? this.playerProgress,
        ghostProgress: ghostProgress ?? this.ghostProgress,
        playerSolved: playerSolved ?? this.playerSolved,
        ghostSolved: ghostSolved ?? this.ghostSolved,
        playerPoints: playerPoints ?? this.playerPoints,
        ghostPoints: ghostPoints ?? this.ghostPoints,
        report: clearReport ? null : (report ?? this.report),
      );
}

/// يدير مراحل السباق ومؤقّته وتقدّم اللاعب والشبح وتقرير النهاية.
class RaceCubit extends Cubit<RaceState> {
  RaceCubit({RaceRepository repository = const SupabaseRaceRepository()})
      : _repository = repository,
        super(const RaceState());

  /// مصدر بيانات السباق (محاكاة محلية حاليًّا بنفس العقد لاحقًا).
  final RaceRepository _repository;

  /// مؤقّت العد التنازلي ثم نبضات السباق، ويُلغى عند الإنهاء أو الإغلاق.
  Timer? _timer;

  /// مسائل السباق الخمس كما يعرضها كارت «مسائل السباق».
  List<RaceProblem> get problems => _repository.problems;

  /// يختار مستوى سرعة الشبح، ولا يُسمح بالتغيير أثناء السباق نفسه
  /// حتى لا تتغير قواعد المنافسة في منتصفها.
  void chooseDifficulty(RaceDifficulty value) {
    if (state.phase == RacePhase.ready || state.phase == RacePhase.finished) {
      emit(state.copyWith(difficulty: value));
    }
  }

  /// يبدأ سباقًا جديدًا من الصفر: يمسح أي تقرير سابق، ويصفّر
  /// التقدّم والنقاط، ويبدأ العد التنازلي قبل الانطلاق.
  void start() {
    _timer?.cancel();
    // تسجيل بدء السباق في قاعدة البيانات بالتوازي مع العد التنازلي.
    _repository.recordStart(state.difficulty);
    emit(
      state.copyWith(
        phase: RacePhase.countdown,
        countdown: 3,
        seconds: 0,
        remainingSeconds: RaceState.raceDurationSeconds,
        playerProgress: 0,
        ghostProgress: 0,
        playerSolved: 0,
        ghostSolved: 0,
        playerPoints: 0,
        ghostPoints: 0,
        clearReport: true,
      ),
    );
    // نبضة كل ثانية تنقص العد التنازلي، وعند الصفر ينطلق السباق.
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.countdown > 1) {
        emit(state.copyWith(countdown: state.countdown - 1));
        return;
      }
      timer.cancel();
      emit(state.copyWith(phase: RacePhase.running, countdown: 0));
      _runTick();
    });
  }

  /// ينهي السباق فورًا بناء على طلب المستخدم من زر «إنهاء السباق»،
  /// ويبني التقرير من التقدّم الحالي كما هو.
  void finish() {
    if (state.phase != RacePhase.running &&
        state.phase != RacePhase.countdown) {
      return;
    }
    _timer?.cancel();
    _emitFinished();
  }

  /// يعيد الشاشة إلى حالة الفريم الافتراضية مع الحفاظ على الصعوبة
  /// المختارة، استعدادًا لسباق جديد.
  void reset() {
    _timer?.cancel();
    emit(RaceState(difficulty: state.difficulty));
  }

  /// نبضات السباق الجاري: كل ثانية يتقدم اللاعب والشبح على
  /// الشريطين، وينقص العداد، وتُحدَّث المسائل المحلولة والنقاط،
  /// حتى يصل أحدهما إلى النهاية أو ينفد الوقت فينتهي السباق.
  void _runTick() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final seconds = state.seconds + 1;

      // تذبذب جيبي بسيط يجعل إيقاع الطرفين طبيعيًّا غير منتظم تمامًا،
      // مع بقاء التقدّم دائمًا إلى الأمام.
      final ghostWobble =
          .0022 * math.sin(seconds * .78) + .001 * math.sin(seconds * .31);
      final ghost = (state.ghostProgress +
              _repository.ghostSpeed(state.difficulty) +
              ghostWobble)
          .clamp(0.0, 1.0);
      final player =
          (state.playerProgress + .022 + .006 * math.sin(seconds * .42))
              .clamp(0.0, 1.0);

      // المسائل المحلولة تتناسب مع التقدّم على المسار كله.
      final playerSolved =
          (player * problems.length).floor().clamp(0, problems.length);
      final ghostSolved =
          (ghost * problems.length).floor().clamp(0, problems.length);
      final playerPoints =
          problems.take(playerSolved).fold(0, (sum, p) => sum + p.points);
      final ghostPoints =
          problems.take(ghostSolved).fold(0, (sum, p) => sum + p.points);

      // العداد ينقص بمعدل محاكاة أسرع من الزمن الحقيقي (150 ثانية
      // في كل نبضة) حتى ينتهي سباق الساعتين في أقل من دقيقة تجربة.
      final remaining = math.max(0, state.remainingSeconds - 150);

      // نهاية السباق: وصول أحد الطرفين لنهاية المسار، أو نفاد
      // الوقت، أو حد أمان لزمن المحاكاة حتى لا يطول بلا نهاية.
      final ended =
          player >= 1 || ghost >= 1 || remaining == 0 || seconds >= 75;

      emit(
        state.copyWith(
          seconds: seconds,
          remainingSeconds: remaining,
          playerProgress: player,
          ghostProgress: ghost,
          playerSolved: playerSolved,
          ghostSolved: ghostSolved,
          playerPoints: playerPoints,
          ghostPoints: ghostPoints,
        ),
      );
      if (ended) {
        timer.cancel();
        _emitFinished();
      }
    });
  }

  /// يبني تقرير النهاية من الحالة الحالية ويصدر حالة الانتهاء،
  /// فتتحدث بطاقتا التقرير وقائمة المسائل من النتيجة الفعلية.
  void _emitFinished() {
    final report = _repository.buildReport(
      playerSeconds: state.seconds,
      // زمن الشبح تقديري من إيقاعه النسبي مقارنة باللاعب.
      ghostSeconds: (state.seconds * .92).round(),
      difficulty: state.difficulty,
      playerSolved: state.playerSolved,
      ghostSolved: state.ghostSolved,
    );
    emit(state.copyWith(phase: RacePhase.finished, report: report));
    // حفظ نتيجة السباق وتقريره في قاعدة البيانات.
    _repository.recordFinish(report, state.difficulty);
  }

  @override
  Future<void> close() {
    // إلغاء المؤقّت عند إغلاق الشاشة حتى لا تصدر حالات بعد التخلص منها.
    _timer?.cancel();
    return super.close();
  }
}
