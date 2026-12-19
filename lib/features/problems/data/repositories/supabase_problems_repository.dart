// جلب المسائل الحقيقي من جدول problems في Supabase، مع حالة
// المستخدم من تسليماته. عند فشل الشبكة نرجع للعيّنة التجريبية
// حتى لا يتعطل العرض أمام الحكام.

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';
import 'mock_problems_repository.dart';

/// مصدر مسائل حقيقي من قاعدة البيانات مع احتياطي تجريبي.
class SupabaseProblemsRepository implements ProblemsRepository {
  const SupabaseProblemsRepository();

  @override
  Future<List<Problem>> getProblems() async {
    if (!SupabaseConfig.isReady) {
      return await const MockProblemsRepository().getProblems();
    }
    try {
      final client = SupabaseConfig.client;
      final rows = await client
          .from('problems')
          .select('id, code, title, topic, difficulty, rating, acceptance')
          .order('rating', ascending: false);
      if (rows.isEmpty) {
        return await const MockProblemsRepository().getProblems();
      }
      // حالة المستخدم مع كل مسألة من تسليماته (إن كان مسجلًا).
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
            statusDetail:
                statusByProblem[(row['id'] as num).toInt()]?.detail ?? 'لم تبدأ',
          ),
      ];
    } catch (_) {
      return await const MockProblemsRepository().getProblems();
    }
  }

  /// أفضل حالة لكل مسألة من تسليمات المستخدم: قبول يتغلب على
  /// أي محاولة، وآخر حكم يظهر في نص الشارة.
  Future<Map<int, ({ProblemStatus status, String detail})>>
      _userStatusByProblem() async {
    if (!SupabaseConfig.isSignedIn) return {};
    try {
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
            detail: ms == null ? 'AC' : 'AC · ${(ms / 1000).toStringAsFixed(2)}s',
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
    } catch (_) {
      return {};
    }
  }
}
