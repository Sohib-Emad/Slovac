// State management for the ghost race (Race) in the Cubit pattern.
//
// The Cubit manages the race's four phases: ready, countdown,
// running, and finished. The initial state when the screen opens is real
// zeros (no race running yet), and pressing "Start the race" begins
// the simulation: a countdown, then player and ghost progress on the two bars
// while a real-time clock counts down the configured race duration, until
// the race ends or the user ends it, so the report is built from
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
    this.durationSeconds = raceDurationSeconds,
    int? remainingSeconds,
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
  }) : remainingSeconds = remainingSeconds ?? durationSeconds;

  /// Default configured race duration: two hours, as in a contest
  /// simulation. The clock counts it down in real time; a race only
  /// ends earlier when a side solves every problem or the user ends it.
  static const raceDurationSeconds = 2 * 3600;

  /// Current race phase.
  final RacePhase phase;

  /// Chosen ghost speed level.
  final RaceDifficulty difficulty;

  /// Current countdown number before the start (3, then 2, then 1).
  final int countdown;

  /// Real seconds elapsed since the race started running.
  final int seconds;

  /// Configured duration of this race in seconds; the countdown timer
  /// and the automatic finish both derive from this setting.
  final int durationSeconds;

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
        durationSeconds,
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
    int? durationSeconds,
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
        durationSeconds: durationSeconds ?? this.durationSeconds,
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
  RaceCubit({
    RaceRepository repository = const SupabaseRaceRepository(),
    int durationSeconds = RaceState.raceDurationSeconds,
    DateTime Function() clock = DateTime.now,
  })  : _repository = repository,
        _clock = clock,
        super(
          RaceState(
            problems: repository.problems,
            durationSeconds: durationSeconds,
          ),
        ) {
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

  /// Wall clock source; injectable so tests can move real time
  /// forward without waiting.
  final DateTime Function() _clock;

  /// Countdown timer, then race ticks; cancelled on finish or close.
  Timer? _timer;

  /// Timer for the ghost typing character by character in its live editor.
  Timer? _ghostTimer;

  /// Wall-clock moment the current race started running, so elapsed and
  /// remaining time are measured in real time instead of counting ticks
  /// (a delayed or coalesced tick can no longer stretch or shrink time).
  DateTime? _runningSince;

  /// Ghost typing pace: always exactly one character per pulse,
  /// with the pulse interval shrinking by level. Beginner types
  /// about 2.4 characters per second, intermediate about 3.3, and
  /// advanced about 5.3, so even the fastest ghost visibly types
  /// character by character instead of jumping in chunks.
  static Duration ghostTickInterval(RaceDifficulty difficulty) =>
      switch (difficulty) {
        RaceDifficulty.easy => const Duration(milliseconds: 420),
        RaceDifficulty.medium => const Duration(milliseconds: 300),
        RaceDifficulty.fast => const Duration(milliseconds: 190),
      };

  /// Thinking-pause multiplier after the last typed character:
  /// a longer pause at line ends, a shorter one after braces,
  /// brackets, and semicolons, so the ghost reads like a person
  /// pausing to think rather than a machine pouring text.
  static double ghostPauseMultiplier(String lastTypedChar) =>
      switch (lastTypedChar) {
        '\n' => 3,
        '{' || '}' || '(' || ')' || ';' => 2,
        ' ' => 1.4,
        _ => 1,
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
        remainingSeconds: state.durationSeconds,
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
      _runningSince = _clock();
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
    _syncClock();
    _emitFinished();
  }

  /// Returns the screen to the ready state with zeros while keeping the
  /// chosen difficulty and race problems, in preparation for a new race.
  void reset() {
    _timer?.cancel();
    _ghostTimer?.cancel();
    _runningSince = null;
    emit(
      RaceState(
        difficulty: state.difficulty,
        problems: state.problems,
        durationSeconds: state.durationSeconds,
      ),
    );
  }

  /// Recomputes elapsed/remaining seconds from the wall clock. Called on
  /// every tick and once more before finishing, so the report uses the
  /// real elapsed time even between ticks.
  void _syncClock() {
    final since = _runningSince;
    if (since == null) return;
    final elapsed = _clock().difference(since).inSeconds;
    final seconds = elapsed.clamp(0, state.durationSeconds);
    emit(
      state.copyWith(
        seconds: seconds,
        remainingSeconds: state.durationSeconds - seconds,
      ),
    );
  }

  /// Re-syncs the displayed clock to real elapsed time right now
  /// (for example when the screen resumes), finishing the race if
  /// the configured duration has run out.
  void refreshClock() {
    if (state.phase != RacePhase.running) return;
    _syncClock();
    if (state.remainingSeconds <= 0) {
      _timer?.cancel();
      _ghostTimer?.cancel();
      _emitFinished();
    }
  }

  /// Running-race ticks: four times a second the clock is re-synced to
  /// real elapsed time, and the race ends when the configured duration
  /// runs out or the player finishes every problem. Ghost progress
  /// is not advanced here at all; it is derived from the ghost's
  /// typed characters in [_runGhostTyping], so its bar, solved
  /// count, and points can never jump ahead of its visible code.
  void _runTick() {
    _timer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      _syncClock();
      final ended = state.playerProgress >= 1 || state.remainingSeconds <= 0;
      if (ended) {
        timer.cancel();
        _ghostTimer?.cancel();
        _emitFinished();
      }
    });
  }

  /// Ghost typing: one character per pulse at the level's calm
  /// interval, with thinking pauses after line ends and braces.
  /// Progress is (solved problems + current code fraction) over
  /// the problem count, so finishing a code block moves the bar
  /// continuously into the next problem with no jump, and a solve
  /// is recorded only when the last character is typed.
  void _runGhostTyping() {
    _ghostTimer?.cancel();
    void schedule() {
      if (state.phase != RacePhase.running) return;
      final full = state.ghostFullCode;
      final lastChar =
          state.ghostTypedChars > 0 && state.ghostTypedChars <= full.length
              ? full[state.ghostTypedChars - 1]
              : '';
      final delay =
          ghostTickInterval(state.difficulty) * ghostPauseMultiplier(lastChar);
      _ghostTimer = Timer(delay, () {
        if (state.phase != RacePhase.running) return;
        final code = state.ghostFullCode;
        final next = state.ghostTypedChars + 1;
        if (next >= code.length) {
          // Last character typed: the solve lands now, the editor
          // resets for the next problem, and progress stays at the
          // same point it had just reached.
          final solved = (state.ghostSolved + 1).clamp(0, problems.length);
          emit(
            state.copyWith(
              ghostTypedChars: 0,
              ghostSolved: solved,
              ghostPoints: problems
                  .take(solved)
                  .fold<int>(0, (sum, p) => sum + p.points),
              ghostProgress: problems.isEmpty ? 0 : solved / problems.length,
            ),
          );
          if (solved >= problems.length) {
            _timer?.cancel();
            _emitFinished();
            return;
          }
        } else {
          emit(
            state.copyWith(
              ghostTypedChars: next,
              ghostProgress: problems.isEmpty
                  ? 0
                  : (state.ghostSolved + next / code.length) / problems.length,
            ),
          );
        }
        schedule();
      });
    }

    schedule();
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
