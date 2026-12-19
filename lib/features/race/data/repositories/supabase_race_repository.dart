// سباق الشبح: المحاكاة نفسها محلية (سرعة الشبح والتقرير)، لكن
// كل سباق يُسجَّل حقيقيًا في races وrace_attempts عند البدء
// والإنهاء، فتاريخ السباقات محفوظ للمستخدم.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/race.dart';
import '../../domain/repositories/race_repository.dart';
import 'mock_race_repository.dart';

/// سباق بمحاكاة محلية وتسجيل حقيقي في قاعدة البيانات.
class SupabaseRaceRepository implements RaceRepository {
  const SupabaseRaceRepository();

  /// محاكاة الشبح المحلية (المسائل والسرعة وبناء التقرير).
  static const _simulation = MockRaceRepository();

  /// معرّف السباق الجاري في قاعدة البيانات، إن سُجّل.
  static int? _currentRaceId;

  @override
  List<RaceProblem> get problems => _simulation.problems;

  /// عناوين مسائل السباق ومواضيعها من جدول problems بأكوادها،
  /// والنقاط من تعريف السباق. عند فشل الجلب يبقى التعريف المحلي
  /// بعناوينه المطابقة للجدول.
  @override
  Future<List<RaceProblem>> loadProblems() async {
    if (!SupabaseConfig.isReady) return problems;
    try {
      final rows = await SupabaseConfig.client
          .from('problems')
          .select('code, title, topic')
          .inFilter('code', [for (final problem in problems) problem.code]);
      final byCode = {
        for (final row in rows) row['code'] as String: row,
      };
      return [
        for (final problem in problems)
          RaceProblem(
            code: problem.code,
            title: (byCode[problem.code]?['title'] as String?) ?? problem.title,
            topic: (byCode[problem.code]?['topic'] as String?) ?? problem.topic,
            points: problem.points,
          ),
      ];
    } catch (_) {
      return problems;
    }
  }

  @override
  double ghostSpeed(RaceDifficulty difficulty) =>
      _simulation.ghostSpeed(difficulty);

  @override
  RaceReport buildReport({
    required int playerSeconds,
    required int ghostSeconds,
    required RaceDifficulty difficulty,
    required int playerSolved,
    required int ghostSolved,
  }) =>
      _simulation.buildReport(
        playerSeconds: playerSeconds,
        ghostSeconds: ghostSeconds,
        difficulty: difficulty,
        playerSolved: playerSolved,
        ghostSolved: ghostSolved,
      );

  @override
  Future<void> recordStart(RaceDifficulty difficulty) async {
    _currentRaceId = null;
    if (!SupabaseConfig.isSignedIn) return;
    try {
      final client = SupabaseConfig.client;
      // معرّفات مسائل السباق من جدول problems بأكوادها.
      final rows = await client
          .from('problems')
          .select('id, code')
          .inFilter('code', [for (final problem in problems) problem.code]);
      final race = await client
          .from('races')
          .insert({
            'user_id': SupabaseConfig.currentUser!.id,
            'problem_ids': [for (final row in rows) row['id']],
            'ghost_level': difficulty.name,
            'status': 'running',
            'started_at': DateTime.now().toUtc().toIso8601String(),
          })
          .select('id')
          .single();
      _currentRaceId = (race['id'] as num).toInt();
    } catch (_) {
      // فشل التسجيل لا يوقف السباق نفسه.
    }
  }

  @override
  Future<void> recordFinish(
    RaceReport report,
    RaceDifficulty difficulty,
  ) async {
    if (!SupabaseConfig.isSignedIn) return;
    try {
      final client = SupabaseConfig.client;
      final userId = SupabaseConfig.currentUser!.id;
      // إن لم يُسجَّل البدء (شبكة مثلًا) ننشئ صف السباق الآن مكتملًا.
      var raceId = _currentRaceId;
      if (raceId == null) {
        final race = await client
            .from('races')
            .insert({
              'user_id': userId,
              'ghost_level': difficulty.name,
              'status': 'running',
              'started_at': DateTime.now().toUtc().toIso8601String(),
            })
            .select('id')
            .single();
        raceId = (race['id'] as num).toInt();
      }
      await client.from('races').update({
        'status': 'finished',
        'score': report.playerPoints,
        'ghost_score': report.ghostPoints,
        'player_solved': report.playerSolvedCount,
        'ghost_solved':
            problems.where((p) => p.points <= report.ghostPoints).length,
        'finished_at': DateTime.now().toUtc().toIso8601String(),
        'report': {
          'player_seconds': report.playerSeconds,
          'ghost_seconds': report.ghostSeconds,
          'player_won': report.playerWon,
          'average_first_solve_minutes': report.averageFirstSolveMinutes,
        },
      }).eq('id', raceId);
      await client.from('race_attempts').insert([
        for (final result in report.results)
          {
            'race_id': raceId,
            'user_id': userId,
            'problem_code': result.problem.code,
            'solved': result.solved,
            'seconds': result.seconds,
            'points': result.solved ? result.problem.points : 0,
          },
      ]);
      _currentRaceId = null;
    } catch (_) {
      // فشل التسجيل لا يخفي تقرير السباق عن المستخدم.
    }
  }
}
