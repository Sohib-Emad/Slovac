// State management for the ghost race (Race) in the Cubit pattern.
//
// The Cubit manages the race's four phases: ready, countdown,
// running, and finished. The initial state when the screen opens is real
// zeros (no race running yet), and pressing "Start the race" begins
// the simulation: a countdown, then player and ghost progress on the two bars every
// second until the race ends or the user ends it, so the report is built from
// the actual result and recorded in the database.

import 'dart:async';
import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/supabase_race_repository.dart';
import '../../domain/entities/race.dart';
import '../../domain/repositories/race_repository.dart';

/// Ghost race state at a given moment: phase, difficulty, timer,
/// player and ghost progress, and the report after finishing.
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

  /// Race duration when it actually starts: two hours as in a contest simulation,
  /// decreasing in the simulation faster than real time so the mock
  /// race ends in under a minute.
  static const raceDurationSeconds = 2 * 3600;

  /// Current race phase.
  final RacePhase phase;

  /// Chosen ghost speed level.
  final RaceDifficulty difficulty;

  /// Current countdown number before the start (3, then 2, then 1).
  final int countdown;

  /// Simulation seconds elapsed since the race started.
  final int seconds;

  /// Remaining time shown in the huge timer in "04:12:38" format.
  final int remainingSeconds;

  /// Player progress on the race bar as a ratio between zero and one.
  final double playerProgress;

  /// Ghost progress on the race bar as a ratio between zero and one.
  final double ghostProgress;

  /// Number of the player's solved problems, by which the problem-list states are built.
  final int playerSolved;

  /// Number of the ghost's solved problems.
  final int ghostSolved;

  /// Player points from their solved problems.
  final int playerPoints;

  /// Ghost points from their solved problems.
  final int ghostPoints;

  /// Post-race report, or null before any race finishes.
  final RaceReport? report;

  /// The five race problems with their titles and topics from the database.
  final List<RaceProblem> problems;

  /// Number of ghost code characters shown so far in its live editor.
  final int ghostTypedChars;

  /// Player's current code in the race editor.
  final String playerCode;

  /// Ghost's current problem: always different from the player's current problem if possible,
  /// so the competition runs in parallel on two different problems.
  RaceProblem? get ghostCurrentProblem {
    if (problems.isEmpty) return null;
    var index = ghostSolved.clamp(0, problems.length - 1);
    if (index == currentProblemIndex && problems.length > 1) {
      index = (index + 1) % problems.length;
    }
    return problems[index];
  }

  /// Ghost's full code for its current problem according to its topic.
  String get ghostFullCode =>
      RaceCubit.ghostCodeFor(ghostCurrentProblem?.topic ?? 'DP');

  /// The part of the ghost's code shown so far, with a typing cursor.
  String get ghostVisibleCode {
    final full = ghostFullCode;
    final count = ghostTypedChars.clamp(0, full.length);
    return '${full.substring(0, count)}▌';
  }

  /// Completion ratio of the ghost's current code.
  double get ghostCodeProgress => ghostFullCode.isEmpty
      ? 0
      : (ghostTypedChars / ghostFullCode.length).clamp(0.0, 1.0);

  /// Player's current problem number from 1 to 5 as shown in "You 3 / 5":
  /// the problem they are working on now, i.e. solved plus one, capped.
  int get playerProblem => math.min(playerSolved + 1, 5);

  /// Ghost's current problem number as shown in "Ghost 2 / 5".
  int get ghostProblem => math.min(ghostSolved + 1, 5);

  /// Index of the current problem in the list (from zero), which is the solved count itself
  /// capped at the last problem, and by it the "In progress" badge is colored.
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

  /// Modified copy of the state. Passing [clearReport] as true zeroes
  /// the report explicitly, because passing report as null alone does not distinguish between
  /// "keep the current report" and "clear it", so the old report stayed
  /// visible when restarting the race.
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

/// Manages the race phases, its timer, player and ghost progress, and the end report.
class RaceCubit extends Cubit<RaceState> {
  RaceCubit({RaceRepository repository = const SupabaseRaceRepository()})
      : _repository = repository,
        super(RaceState(problems: repository.problems)) {
    _loadProblems();
  }

  /// Fetches the race problems' real titles and topics from the database
  /// and updates the displayed list with them.
  Future<void> _loadProblems() async {
    final problems = await _repository.loadProblems();
    if (!isClosed) emit(state.copyWith(problems: problems));
  }

  /// Race data source (local simulation currently, with the same contract later).
  final RaceRepository _repository;

  /// Countdown timer, then race ticks; cancelled on finish or close.
  Timer? _timer;

  /// Timer for the ghost typing character by character in its live editor.
  Timer? _ghostTimer;

  /// Ghost typing speed in characters per tick according to the student's level:
  /// beginner relaxed, intermediate faster, advanced fast.
  static int ghostCharsPerTick(RaceDifficulty difficulty) =>
      switch (difficulty) {
        RaceDifficulty.easy => 2,
        RaceDifficulty.medium => 5,
        RaceDifficulty.fast => 11,
      };

  /// Short sample solution code for each topic that the ghost types in front of the student.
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

  /// Updating the player's code while typing in the race editor.
  void setPlayerCode(String value) => emit(state.copyWith(playerCode: value));

  /// Player submitting their current problem: they actually advance if they wrote a solution containing
  /// output printing, and move to the next problem in the spirit of competition.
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

  /// The five race problems as shown by the "Race problems" card.
  List<RaceProblem> get problems => state.problems;

  /// Chooses the ghost speed level; changing it during the race itself is not allowed
  /// so the competition rules do not change midway.
  void chooseDifficulty(RaceDifficulty value) {
    if (state.phase == RacePhase.ready || state.phase == RacePhase.finished) {
      emit(state.copyWith(difficulty: value));
    }
  }

  /// Starts a new race from zero: clears any previous report, zeroes
  /// progress and points, and starts the countdown before the start.
  void start() {
    _timer?.cancel();
    // Recording the race start in the database in parallel with the countdown.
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
    // A tick every second decreases the countdown, and at zero the race starts.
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

  /// Ends the race immediately at the user's request from the "End race" button,
  /// and builds the report from the current progress as it is.
  void finish() {
    if (state.phase != RacePhase.running &&
        state.phase != RacePhase.countdown) {
      return;
    }
    _timer?.cancel();
    _ghostTimer?.cancel();
    _emitFinished();
  }

  /// Returns the screen to the ready state with zeros while keeping the
  /// chosen difficulty and race problems, in preparation for a new race.
  void reset() {
    _timer?.cancel();
    _ghostTimer?.cancel();
    emit(RaceState(difficulty: state.difficulty, problems: state.problems));
  }

  /// Running-race ticks: every second the player and ghost advance on
  /// the two bars, the timer decreases, and solved problems and points update,
  /// until one of them reaches the end or time runs out and the race ends.
  void _runTick() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final seconds = state.seconds + 1;

      // Simple sinusoidal wobble making both sides' rhythm natural, not perfectly regular,
      // while progress always stays forward.
      final ghostWobble =
          .0022 * math.sin(seconds * .78) + .001 * math.sin(seconds * .31);
      final ghost = (state.ghostProgress +
              _repository.ghostSpeed(state.difficulty) +
              ghostWobble)
          .clamp(0.0, 1.0);
      // Player progress is real: it only moves when they submit a problem themselves.
      final player = state.playerProgress;
      final playerSolved = state.playerSolved;
      final ghostSolved =
          (ghost * problems.length).floor().clamp(0, problems.length);
      final playerPoints = state.playerPoints;
      final ghostPoints =
          problems.take(ghostSolved).fold(0, (sum, p) => sum + p.points);

      // The timer decreases at a simulation rate faster than real time (150 seconds
      // per tick) so the two-hour race ends in under a minute of trial.
      final remaining = math.max(0, state.remainingSeconds - 150);

      // Race end: one side reaching the track end, time running
      // out, or a safety limit on simulation time so it does not drag on endlessly.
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

  /// Ghost typing ticks: characters appear in its editor every quarter second at its
  /// level's speed, and when its code completes it starts a new problem from zero.
  void _runGhostTyping() {
    _ghostTimer?.cancel();
    _ghostTimer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (state.phase != RacePhase.running) {
        timer.cancel();
        return;
      }
      final full = state.ghostFullCode;
      // A natural thinking pause at a line end: the ghost looks alive, not a machine.
      final atLineEnd = state.ghostTypedChars > 0 &&
          state.ghostTypedChars < full.length &&
          full[state.ghostTypedChars - 1] == '\n';
      if (atLineEnd && state.seconds % 2 == 0) return;
      var next = state.ghostTypedChars + ghostCharsPerTick(state.difficulty);
      if (next >= full.length) next = 0;
      emit(state.copyWith(ghostTypedChars: next));
    });
  }

  /// Builds the end report from the current state and emits the finished state,
  /// so the report card and problem list update from the actual result.
  void _emitFinished() {
    final report = _repository.buildReport(
      playerSeconds: state.seconds,
      // Ghost time is estimated from its relative pace compared with the player.
      ghostSeconds: (state.seconds * .92).round(),
      difficulty: state.difficulty,
      playerSolved: state.playerSolved,
      ghostSolved: state.ghostSolved,
    );
    emit(state.copyWith(phase: RacePhase.finished, report: report));
    // Saving the race result and report in the database.
    _repository.recordFinish(report, state.difficulty);
  }

  @override
  Future<void> close() {
    // Cancelling the timer when the screen closes so no states are emitted after disposal.
    _timer?.cancel();
    _ghostTimer?.cancel();
    return super.close();
  }
}
