// عقد مصدر بيانات لوحة التدريب.
//
// الشاشة والـ Cubit يتعاملان مع هذه الواجهة فقط، فلا يعرفان إن كانت
// البيانات تجريبية (Mock) أم قادمة من خادم حقيقي لاحقًا.

import '../entities/dashboard_snapshot.dart';

/// مصدر بيانات لوحة التدريب: يجلب لقطة الملخّص الحالية للمتدرّب.
abstract class DashboardRepository {
  /// يجلب لقطة ملخّص التدريب (الأرقام والموضوعات والجلسة القادمة).
  Future<DashboardSnapshot> loadSnapshot();
}
