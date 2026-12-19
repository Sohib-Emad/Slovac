// عقد بيانات الفريق؛ تعتمد عليه طبقة العرض بدل ربطها بالتخزين أو
// بالخادم، فيمكن استبدال التنفيذ التجريبي بخدمة حقيقية لاحقًا.

import '../entities/team_student.dart';

/// مصدر بيانات الفريق: قائمة الأعضاء ورابط دعوة الفريق.
abstract interface class TeamRepository {
  /// يجلب أعضاء الفريق وبيانات تقدمهم.
  Future<List<TeamStudent>> loadStudents();

  /// رابط دعوة الفريق الذي ينسخه الكوتش ويشاركه مع الطلاب.
  String get inviteLink;

  /// ينشئ فريقًا جديدًا والمستخدم الحالي كوتشه، ويرجع كود الدعوة.
  Future<String> createTeam(String name);

  /// ينضم المستخدم الحالي لفريق بكود دعوته.
  Future<void> joinTeamByCode(String code);

  /// الكوتش يضيف عضوًا بهاندل Codeforces الخاص به.
  Future<void> addMemberByHandle(String handle);
}
