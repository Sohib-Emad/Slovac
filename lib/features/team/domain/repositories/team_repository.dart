// عقد بيانات الفريق؛ تعتمد عليه طبقة العرض بدل ربطها بالتخزين أو
// بالخادم، فيمكن استبدال التنفيذ التجريبي بخدمة حقيقية لاحقًا.

import '../entities/team_student.dart';

/// مصدر بيانات الفريق: قائمة الأعضاء ورابط دعوة الفريق.
abstract interface class TeamRepository {
  /// يجلب أعضاء الفريق وبيانات تقدمهم.
  Future<List<TeamStudent>> loadStudents();

  /// رابط دعوة الفريق الذي ينسخه الكوتش ويشاركه مع الطلاب.
  String get inviteLink;
}
