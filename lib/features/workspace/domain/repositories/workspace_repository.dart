// عقد خدمات مساحة الكود: تشغيل الأمثلة والإدخال المخصص والإرسال.
//
// التنفيذ الحالي محاكاة محلية للتجربة دون خادم، وطبقة العرض تعتمد
// على هذا العقد فقط فيُستبدل التنفيذ بخدمة محكّم حقيقية لاحقًا
// دون تغيير الشاشة أو الـ Cubit.

import '../entities/workspace_result.dart';

/// واجهة عمليات المحكّم التي تحتاجها شاشة مساحة الكود.
abstract interface class WorkspaceRepository {
  /// يشغّل الحل على أمثلة المسألة ويعيد نتيجته.
  ///
  /// [code] نص الحل الحالي و[language] اسم لغة البرمجة المختارة.
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  });

  /// يشغّل الحل على إدخال مخصص كتبه المستخدم بنفسه.
  ///
  /// [input] نص الإدخال بصيغة المسألة نفسها: n m ثم الطرق ثم s t.
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  });

  /// يرسل الحل للتحكيم الكامل ويعيد الحكم النهائي.
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  });
}
