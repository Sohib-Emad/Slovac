// بيانات محلية واقعية لتجربة حالات القائمة والفلاتر قبل ربط الـ API.
import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';

class MockProblemsRepository implements ProblemsRepository {
  const MockProblemsRepository();

  @override
  Future<List<Problem>> getProblems() async => _problems;

  static final List<Problem> _problems = [
    Problem(id: 'two-sum', title: 'مجموع زوجي', topic: 'Arrays', difficulty: ProblemDifficulty.easy, progress: ProblemProgress.solved, attempts: 1, updatedAt: DateTime(2026, 12, 14), acceptance: 82),
    Problem(id: 'coin-change', title: 'تغيير العملات', topic: 'DP', difficulty: ProblemDifficulty.medium, progress: ProblemProgress.attempted, attempts: 3, updatedAt: DateTime(2026, 12, 13), acceptance: 46),
    Problem(id: 'shortest-path', title: 'أقصر مسار', topic: 'Graphs', difficulty: ProblemDifficulty.medium, progress: ProblemProgress.solved, attempts: 2, updatedAt: DateTime(2026, 12, 12), acceptance: 61),
    Problem(id: 'activity-selection', title: 'اختيار الأنشطة', topic: 'Greedy', difficulty: ProblemDifficulty.easy, progress: ProblemProgress.newProblem, attempts: 0, updatedAt: DateTime(2026, 12, 11), acceptance: 74),
    Problem(id: 'prime-pairs', title: 'أزواج الأعداد الأولية', topic: 'Math', difficulty: ProblemDifficulty.hard, progress: ProblemProgress.attempted, attempts: 4, updatedAt: DateTime(2026, 12, 10), acceptance: 29),
    Problem(id: 'palindrome', title: 'أطول مقطع متناظر', topic: 'Strings', difficulty: ProblemDifficulty.medium, progress: ProblemProgress.newProblem, attempts: 0, updatedAt: DateTime(2026, 12, 9), acceptance: 53),
    Problem(id: 'islands', title: 'عدد الجزر', topic: 'Graphs', difficulty: ProblemDifficulty.easy, progress: ProblemProgress.solved, attempts: 1, updatedAt: DateTime(2026, 12, 8), acceptance: 68),
    Problem(id: 'knapsack', title: 'حقيبة بسعة محدودة', topic: 'DP', difficulty: ProblemDifficulty.hard, progress: ProblemProgress.newProblem, attempts: 0, updatedAt: DateTime(2026, 12, 7), acceptance: 34),
  ];
}
