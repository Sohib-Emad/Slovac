// عقد مستودع مسار التعلم: الدروس من قاعدة البيانات، وتقدم كل
// مستخدم محفوظ باسمه فقط (RLS مالك فقط).

import '../entities/learning_lesson.dart';

/// مصدر دروس المسار وتقدم المستخدم فيها.
abstract class LearningRepository {
  /// كل دروس المسار مرتبة بمراحلها وترتيبها داخل المرحلة.
  Future<List<LearningLesson>> getLessons();

  /// معرّفات الدروس التي أكملها المستخدم الحالي.
  Future<Set<String>> getCompletedSlugs();

  /// حفظ إكمال درس مع نتيجة سؤاله التفاعلي.
  Future<void> markCompleted(String slug, {required bool correct});

  /// حفظ إتمام التدريب العملي داخل درس مع كود الطالب.
  Future<void> markPracticeCompleted(String slug, {required String code});

  /// لغة البرمجة المختارة في بروفايل المستخدم، والافتراضي C++.
  Future<ProgrammingLanguage> getPreferredLanguage();

  /// حفظ لغة البرمجة المختارة في بروفايل المستخدم.
  Future<void> setPreferredLanguage(ProgrammingLanguage language);
}
