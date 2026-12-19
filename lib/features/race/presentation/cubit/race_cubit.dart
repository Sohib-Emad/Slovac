// إدارة حالة سباق الشبح (Race) بنمط Cubit.
//
// الـ Cubit يدير مراحل السباق الأربع: الاستعداد، والعد التنازلي،
// والجري، والانتهاء. الحالة الابتدائية عند فتح الشاشة أصفار
// حقيقية (لا سباق جارٍ بعد)، وعند الضغط على «ابدأ السباق» تبدأ
// المحاكاة: عدّ تنازلي، ثم تقدّم اللاعب والشبح على الشريطين كل
// ثانية حتى ينتهي السباق أو ينهيه المستخدم، فيُبنى التقرير من
// النتيجة الفعلية ويُسجَّل في قاعدة البيانات.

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
    this.remainingSeconds = raceDurationSeconds,
    this.playerProgress = 0,
    this.ghostProgress = 0,
    this.playerSolved = 0,
    this.ghostSolved = 0,
    this.playerPoints = 0,
    this.ghostPoints = 0,
    this.report,
    this.problems = const [],
    this.ghostTypedChars = 0,
    this.playerCode = '',
  });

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

  /// مسائل السباق الخمس بعناوينها ومواضيعها من قاعدة البيانات.
  final List<RaceProblem> problems;

  /// عدد حروف كود الشبح التي ظهرت حتى الآن في محرره الحي.
  final int ghostTypedChars;

  /// كود اللاعب الحالي في محرر السباق.
  final String playerCode;

  /// مسألة الشبح الحالية: دائمًا غير مسألة اللاعب الحالية إن أمكن،
  /// حتى تكون المنافسة متوازية على مسألتين مختلفتين.
  RaceProblem? get ghostCurrentProblem {
    if (problems.isEmpty) return null;
    var index = ghostSolved.clamp(0, problems.length - 1);
    if (index == currentProblemIndex && problems.length > 1) {
      index = (index + 1) % problems.length;
    }
    return problems[index];
  }

  /// كود الشبح الكامل لمسألته الحالية بحسب موضوعها.
  String get ghostFullCode =>
      RaceCubit.ghostCodeFor(ghostCurrentProblem?.topic ?? 'DP');

  /// الجزء الظاهر من كود الشبح حتى الآن مع مؤشر كتابة.
  String get ghostVisibleCode {
    final full = ghostFullCode;
    final count = ghostTypedChars.clamp(0, full.length);
    return '${full.substring(0, count)}▌';
  }

  /// نسبة اكتمال كود الشبح الحالي.
  double get ghostCodeProgress => ghostFullCode.isEmpty
      ? 0
      : (ghostTypedChars / ghostFullCode.length).clamp(0.0, 1.0);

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
        problems,
        ghostTypedChars,
        playerCode,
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
    List<RaceProblem>? problems,
    int? ghostTypedChars,
    String? playerCode,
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
        problems: problems ?? this.problems,
        ghostTypedChars: ghostTypedChars ?? this.ghostTypedChars,
        playerCode: playerCode ?? this.playerCode,
      );
}

/// يدير مراحل السباق ومؤقّته وتقدّم اللاعب والشبح وتقرير النهاية.
class RaceCubit extends Cubit<RaceState> {
  RaceCubit({RaceRepository repository = const SupabaseRaceRepository()})
      : _repository = repository,
        super(RaceState(problems: repository.problems)) {
    _loadProblems();
  }

  /// يجلب عناوين مسائل السباق ومواضيعها الحقيقية من قاعدة
  /// البيانات ويحدّث القائمة الظاهرة بها.
  Future<void> _loadProblems() async {
    final problems = await _repository.loadProblems();
    if (!isClosed) emit(state.copyWith(problems: problems));
  }

  /// مصدر بيانات السباق (محاكاة محلية حاليًّا بنفس العقد لاحقًا).
  final RaceRepository _repository;

  /// مؤقّت العد التنازلي ثم نبضات السباق، ويُلغى عند الإنهاء أو الإغلاق.
  Timer? _timer;

  /// مؤقّت كتابة الشبح حرفًا حرفًا في محرره الحي.
  Timer? _ghostTimer;

  /// سرعة كتابة الشبح بالحروف في النبضة بحسب مستوى الطالب:
  /// مبتدئ بالراحة، متوسط أسرع، متقدم سريع.
  static int ghostCharsPerTick(RaceDifficulty difficulty) =>
      switch (difficulty) {
        RaceDifficulty.easy => 2,
        RaceDifficulty.medium => 5,
        RaceDifficulty.fast => 11,
      };

  /// كود حل نموذجي قصير لكل موضوع يكتبه الشبح أمام الطالب.
  static String ghostCodeFor(String topic) => switch (topic) {
        'Graphs' => r'''vector<vector<int>> g(n);
vector<int> dist(n, -1);
queue<int> q;
q.push(s); dist[s] = 0;
while (!q.empty()) {
  int u = q.front(); q.pop();
  for (int v : g[u])
    if (dist[v] == -1) {
      dist[v] = dist[u] + 1;
      q.push(v);
    }
}
cout << dist[t];''',
        'Greedy' => r'''sort(a.begin(), a.end(),
  [](auto &x, auto &y){
    return x.second < y.second;
  });
int ans = 0, last = -1e9;
for (auto &p : a) {
  if (p.first >= last) {
    ans++;
    last = p.second;
  }
}
cout << ans;''',
        'Trees' => r'''int dfs(int u, int p) {
  int best = 0;
  for (int v : g[u]) if (v != p) {
    int h = dfs(v, u) + 1;
    ans = max(ans, best + h);
    best = max(best, h);
  }
  return best;
}
cout << ans;''',
        'Strings' => r'''vector<int> pi(n, 0);
for (int i = 1; i < n; i++) {
  int j = pi[i - 1];
  while (j > 0 && s[i] != s[j])
    j = pi[j - 1];
  if (s[i] == s[j]) j++;
  pi[i] = j;
}
cout << pi[n - 1];''',
        'Binary Search' => r'''long long lo = 1, hi = 1e9;
while (lo < hi) {
  long long mid = (lo + hi) / 2;
  if (can(mid)) hi = mid;
  else lo = mid + 1;
}
cout << lo;''',
        _ => r'''vector<long long> dp(n + 1, 0);
for (int i = 1; i <= n; i++) {
  dp[i] = max(dp[i - 1],
    (i >= 2 ? dp[i - 2] : 0) + a[i - 1]);
}
cout << dp[n];''',
      };

  /// تحديث كود اللاعب أثناء الكتابة في محرر السباق.
  void setPlayerCode(String value) => emit(state.copyWith(playerCode: value));

  /// تسليم اللاعب لمسألته الحالية: يتقدم فعليًا إن كتب حلًا فيه
  /// طباعة ناتج، وينتقل للمسألة التالية بروح المنافسة.
  bool submitPlayerProblem() {
    if (state.phase != RacePhase.running) return false;
    final code = state.playerCode;
    final ok = code.trim().length >= 30 &&
        (code.contains('cout') || code.contains('print'));
    if (!ok) return false;
    final solved = (state.playerSolved + 1).clamp(0, problems.length);
    final points = problems.take(solved).fold(0, (sum, p) => sum + p.points);
    emit(
      state.copyWith(
        playerSolved: solved,
        playerPoints: points,
        playerProgress: problems.isEmpty ? 0 : solved / problems.length,
        playerCode: '',
      ),
    );
    if (solved >= problems.length) {
      _timer?.cancel();
      _ghostTimer?.cancel();
      _emitFinished();
    }
    return true;
  }

  /// مسائل السباق الخمس كما يعرضها كارت «مسائل السباق».
  List<RaceProblem> get problems => state.problems;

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
        ghostTypedChars: 0,
        playerCode: '',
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
      _runGhostTyping();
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
    _ghostTimer?.cancel();
    _emitFinished();
  }

  /// يعيد الشاشة إلى حالة الاستعداد بأصفار مع الحفاظ على
  /// الصعوبة المختارة ومسائل السباق، استعدادًا لسباق جديد.
  void reset() {
    _timer?.cancel();
    _ghostTimer?.cancel();
    emit(RaceState(difficulty: state.difficulty, problems: state.problems));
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
      // تقدّم اللاعب حقيقي: لا يتحرك إلا عندما يسلّم مسألة بنفسه.
      final player = state.playerProgress;
      final playerSolved = state.playerSolved;
      final ghostSolved =
          (ghost * problems.length).floor().clamp(0, problems.length);
      final playerPoints = state.playerPoints;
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

  /// نبضات كتابة الشبح: حروف تظهر في محرره كل ربع ثانية بسرعة
  /// مستواه، وعند اكتمال كوده يبدأ مسألة جديدة من الصفر.
  void _runGhostTyping() {
    _ghostTimer?.cancel();
    _ghostTimer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (state.phase != RacePhase.running) {
        timer.cancel();
        return;
      }
      final full = state.ghostFullCode;
      // وقفة تفكير طبيعية عند نهاية سطر: الشبح يبان حي مش آلة.
      final atLineEnd = state.ghostTypedChars > 0 &&
          state.ghostTypedChars < full.length &&
          full[state.ghostTypedChars - 1] == '\n';
      if (atLineEnd && state.seconds % 2 == 0) return;
      var next = state.ghostTypedChars + ghostCharsPerTick(state.difficulty);
      if (next >= full.length) next = 0;
      emit(state.copyWith(ghostTypedChars: next));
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
    _ghostTimer?.cancel();
    return super.close();
  }
}
