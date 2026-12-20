// Local mock implementation of the problem-fetching contract, with data matching the real Figma frame.
//
// The six rows here are the same ones shown in the "Problems" frame (the names,
// codes, topics, levels, and colored statuses), so the screen matches
// the design during development and before a real API is wired up. When it is,
// only this implementation is replaced and the rest of the code stays as is.

import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';

/// Mock data source that returns a fixed sample of problems from memory.
class MockProblemsRepository implements ProblemsRepository {
  /// Const constructor, because the implementation holds no mutable state.
  const MockProblemsRepository();

  /// Returns the full sample list immediately, with no network wait.
  ///
  /// The list is fixed and does not change between calls, so the screen's search
  /// and filtering results are predictable and testable.
  @override
  Future<List<Problem>> getProblems() async => _problems;

  /// The six problem-table rows as in Figma, in the same order they appear.
  static const List<Problem> _problems = [
    Problem(
      id: 'shortest-path-network',
      title: 'أقصر طريق في الشبكة',
      topic: 'DP',
      rating: 1730,
      acceptance: 62,
      status: ProblemStatus.accepted,
      code: '1730C',
      level: 'متوسط',
      statusDetail: 'AC · 0.42s',
    ),
    Problem(
      id: 'connected-components',
      title: 'مكونات متصلة',
      topic: 'Graphs',
      rating: 1791,
      acceptance: 55,
      status: ProblemStatus.attempted,
      code: '1791F',
      level: 'متوسط',
      statusDetail: 'محاولتان',
    ),
    Problem(
      id: 'activity-selection',
      title: 'اختيار الأنشطة',
      topic: 'Greedy',
      rating: 1846,
      acceptance: 71,
      status: ProblemStatus.wrongAnswer,
      code: '1846E',
      level: 'سهل',
      statusDetail: 'WA · test 7',
    ),
    Problem(
      id: 'count-ways',
      title: 'عدّ الطرق',
      topic: 'DP',
      rating: 1675,
      acceptance: 44,
      status: ProblemStatus.notTried,
      code: '1675C',
      level: 'صعب',
      statusDetail: 'لم تبدأ',
    ),
    Problem(
      id: 'shortest-cycle',
      title: 'أقصر دورة',
      topic: 'Graphs',
      rating: 1705,
      acceptance: 48,
      status: ProblemStatus.notTried,
      code: '1705E',
      level: 'صعب',
      statusDetail: 'لم تبدأ',
    ),
    Problem(
      id: 'array-partition',
      title: 'تقسيم المصفوفة',
      topic: 'Math',
      rating: 1741,
      acceptance: 78,
      status: ProblemStatus.accepted,
      code: '1741B',
      level: 'سهل',
      statusDetail: 'AC · 0.18s',
    ),
  ];
}
