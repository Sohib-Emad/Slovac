// Real problem fetching from the problems table in Supabase, with the user's
// status from their submissions. On network failure the error reaches the screen with
// a retry option, and no mock problems are shown.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';

/// Real problem source backed only by the database.
class SupabaseProblemsRepository implements ProblemsRepository {
  const SupabaseProblemsRepository();

  @override
  Future<List<Problem>> getProblems() async {
    if (!SupabaseConfig.isReady) {
      throw StateError('الباكاند غير مهيأ');
    }
    {
      final client = SupabaseConfig.client;
      final rows = await client
          .from('problems')
          .select('id, code, title, topic, difficulty, rating, acceptance')
          .order('rating', ascending: false);
      // The user's status for each problem, from their submissions (if signed in).
      final statusByProblem = await _userStatusByProblem();
      return [
        for (final row in rows)
          Problem(
            id: '${row['id']}',
            title: (row['title'] as String?) ?? '',
            topic: (row['topic'] as String?) ?? '',
            rating: (row['rating'] as num?)?.toInt() ?? 0,
            acceptance: (row['acceptance'] as num?)?.toInt() ?? 0,
            status: statusByProblem[(row['id'] as num).toInt()]?.status ??
                ProblemStatus.notTried,
            code: (row['code'] as String?) ?? '',
            level: (row['difficulty'] as String?) ?? '',
            statusDetail: statusByProblem[(row['id'] as num).toInt()]?.detail ??
                'لم تبدأ',
          ),
      ];
    }
  }

  /// The best status for each problem from the user's submissions: an acceptance beats
  /// any attempt, and the latest verdict is shown in the badge text.
  Future<Map<int, ({ProblemStatus status, String detail})>>
      _userStatusByProblem() async {
    if (!SupabaseConfig.isSignedIn) return {};
    {
      final rows = await SupabaseConfig.client
          .from('submissions')
          .select('problem_id, verdict, runtime_ms')
          .eq('user_id', SupabaseConfig.currentUser!.id)
          .order('created_at', ascending: false);
      final result = <int, ({ProblemStatus status, String detail})>{};
      final attempts = <int, int>{};
      for (final row in rows) {
        final problemId = (row['problem_id'] as num?)?.toInt();
        if (problemId == null) continue;
        attempts[problemId] = (attempts[problemId] ?? 0) + 1;
        final verdict = (row['verdict'] as String?) ?? '';
        final existing = result[problemId];
        if (verdict == 'AC') {
          final ms = (row['runtime_ms'] as num?)?.toInt();
          result[problemId] = (
            status: ProblemStatus.accepted,
            detail:
                ms == null ? 'AC' : 'AC · ${(ms / 1000).toStringAsFixed(2)}s',
          );
        } else if (existing == null) {
          result[problemId] = (
            status: verdict == 'TLE'
                ? ProblemStatus.timeLimit
                : ProblemStatus.wrongAnswer,
            detail: '$verdict · محاولة ${attempts[problemId]}',
          );
        }
      }
      return result;
    }
  }
}
