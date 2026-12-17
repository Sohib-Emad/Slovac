// عقد جلب محتوى نص المسألة وشرحها البصري.
//
// طبقة العرض تعتمد على هذا العقد فقط، فيمكن استبدال البيانات
// التجريبية الحالية بطلبات API لاحقًا دون تغيير الشاشة أو الـ Cubit.

import '../entities/problem_statement.dart';

/// واجهة مصدر محتوى المسألة وشرحها.
abstract interface class ProblemStatementRepository {
  /// يجلب محتوى المسألة ذات المعرّف [problemId] كاملًا مع شرحها.
  ///
  /// يُرجع مستقبلًا يكتمل بالمحتوى، أو يرمي استثناءً عند الفشل
  /// ليتولّى الـ Cubit تحويله إلى رسالة خطأ مفهومة للمستخدم.
  Future<ProblemStatement> getStatement(String problemId);
}
