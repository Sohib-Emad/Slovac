// تنفيذ تجريبي محلي لعقد جلب المسائل، ببيانات مطابقة لجدول Figma.
//
// الصفوف العشرة هنا هي نفسها الظاهرة في فريم «01 Problems» بملف Figma
// (الأسماء والموضوعات والصعوبات ونسب القبول والحالات)، حتى تطابق الشاشة
// التصميم أثناء التطوير وقبل ربط API حقيقي. عند الربط يُستبدل هذا
// التنفيذ وحده ويبقى باقي الكود كما هو.

import '../../domain/entities/problem.dart';
import '../../domain/repositories/problems_repository.dart';

/// مصدر بيانات تجريبي يُرجع عيّنة مسائل ثابتة من الذاكرة.
class MockProblemsRepository implements ProblemsRepository {
  /// منشئ ثابت، لأن التنفيذ لا يحمل أي حالة متغيّرة.
  const MockProblemsRepository();

  /// يُرجع قائمة العيّنة كاملة فورًا دون أي انتظار شبكة.
  ///
  /// القائمة ثابتة لا تتغيّر بين النداءات، فنتائج البحث والفلترة
  /// في الشاشة قابلة للتنبؤ والاختبار.
  @override
  Future<List<Problem>> getProblems() async => _problems;

  /// صفوف جدول المسائل العشرة كما في Figma، بترتيب ظهورها نفسه.
  static const List<Problem> _problems = [
    Problem(
      id: 'minimum-time',
      title: 'أقل وقت للوصول',
      topic: 'Graphs',
      rating: 1500,
      acceptance: 62,
      status: ProblemStatus.wrongAnswer,
    ),
    Problem(
      id: 'array-partition',
      title: 'تقسيم المصفوفة',
      topic: 'DP',
      rating: 1400,
      acceptance: 71,
      status: ProblemStatus.accepted,
    ),
    Problem(
      id: 'two-shortest-paths',
      title: 'أقصر طريقين',
      topic: 'Graphs',
      rating: 1700,
      acceptance: 48,
      status: ProblemStatus.notTried,
    ),
    Problem(
      id: 'number-game',
      title: 'لعبة الأرقام',
      topic: 'DP',
      rating: 1700,
      acceptance: 44,
      status: ProblemStatus.timeLimit,
    ),
    Problem(
      id: 'task-distribution',
      title: 'توزيع المهام',
      topic: 'Greedy',
      rating: 1200,
      acceptance: 78,
      status: ProblemStatus.accepted,
    ),
    Problem(
      id: 'longest-subsequence',
      title: 'أطول تتابع',
      topic: 'DP',
      rating: 1600,
      acceptance: 52,
      status: ProblemStatus.wrongAnswer,
    ),
    Problem(
      id: 'sorted-matrix-search',
      title: 'بحث في مصفوفة مرتبة',
      topic: 'Math',
      rating: 1100,
      acceptance: 84,
      status: ProblemStatus.accepted,
    ),
    Problem(
      id: 'tree-paths',
      title: 'شجرة المسارات',
      topic: 'Graphs',
      rating: 1900,
      acceptance: 36,
      status: ProblemStatus.notTried,
    ),
    Problem(
      id: 'minimum-coins',
      title: 'عملات بأقل عدد',
      topic: 'Greedy',
      rating: 1300,
      acceptance: 69,
      status: ProblemStatus.notTried,
    ),
    Problem(
      id: 'fair-division',
      title: 'قسمة عادلة',
      topic: 'Math',
      rating: 1500,
      acceptance: 57,
      status: ProblemStatus.notTried,
    ),
  ];
}
