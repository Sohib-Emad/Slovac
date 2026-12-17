// تنفيذ تجريبي محلي لعقد جلب المسائل، ببيانات مطابقة لفريم Figma الحقيقي.
//
// الصفوف الستة هنا هي نفسها الظاهرة في فريم «المسائل» (الأسماء
// والأكواد والموضوعات والمستويات والحالات الملوّنة)، حتى تطابق
// الشاشة التصميم أثناء التطوير وقبل ربط API حقيقي. عند الربط
// يُستبدل هذا التنفيذ وحده ويبقى باقي الكود كما هو.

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

  /// صفوف جدول المسائل الستة كما في Figma، بترتيب ظهورها نفسه.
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
