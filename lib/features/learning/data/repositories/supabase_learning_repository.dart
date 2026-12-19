// دروس مسار التعلم وتقدم المستخدم من Supabase.
//
// الدروس مقروءة للجميع ولا تُكتب من العميل، والتقدم في جدول
// lesson_progress بسياسة RLS مالك فقط: كل مستخدم يرى ويكتب
// تقدمه وحده. لا محتوى تجريبي عند فشل الشبكة؛ الخطأ يصل للشاشة.

import '../../../../core/supabase/supabase_config.dart';
import '../../../problem_statement/domain/entities/problem_statement.dart';
import '../../domain/entities/learning_lesson.dart';
import '../../domain/repositories/learning_repository.dart';

/// مصدر مسار التعلم الحقيقي من قاعدة البيانات فقط.
class SupabaseLearningRepository implements LearningRepository {
  const SupabaseLearningRepository();

  @override
  Future<List<LearningLesson>> getLessons() async {
    if (!SupabaseConfig.isReady) {
      throw StateError('الباكاند غير مهيأ');
    }
    final rows = await SupabaseConfig.client
        .from('learning_lessons')
        .select(
          'slug, stage, title, goal, frames, code_example, question, '
          'problem_code',
        )
        .order('sort_order');
    return [for (final row in rows) _parseLesson(row)];
  }

  @override
  Future<Set<String>> getCompletedSlugs() async {
    if (!SupabaseConfig.isReady || !SupabaseConfig.isSignedIn) {
      return const {};
    }
    final rows = await SupabaseConfig.client
        .from('lesson_progress')
        .select('lesson_slug');
    return {for (final row in rows) row['lesson_slug'] as String};
  }

  @override
  Future<void> markCompleted(String slug, {required bool correct}) async {
    if (!SupabaseConfig.isReady) {
      throw StateError('الباكاند غير مهيأ');
    }
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('سجّل دخولك لحفظ تقدمك');
    }
    // upsert على المفتاح المركب: إعادة الدرس تحدّث نتيجته ولا تكرره.
    await SupabaseConfig.client.from('lesson_progress').upsert({
      'user_id': userId,
      'lesson_slug': slug,
      'status': 'completed',
      'score': correct ? 1 : 0,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  // تحويل صف الدرس من قاعدة البيانات إلى كيان الشاشة.
  LearningLesson _parseLesson(Map<String, dynamic> row) {
    final frames = <ExplanationFrame>[];
    for (final raw in (row['frames'] as List? ?? const [])) {
      final frame = (raw as Map).map((k, v) => MapEntry('$k', v));
      final scene = ((frame['scene'] as Map?) ?? const {})
          .map((k, v) => MapEntry('$k', v));
      frames.add(ExplanationFrame(
        heading: (frame['heading'] as String?) ?? '',
        body: (frame['body'] as String?) ?? '',
        scene: VisualScene(
          kind: (scene['kind'] as String?) ?? '',
          data: scene,
        ),
      ));
    }
    final question = ((row['question'] as Map?) ?? const {})
        .map((k, v) => MapEntry('$k', v));
    return LearningLesson(
      slug: row['slug'] as String,
      stage: (row['stage'] as String?) ?? 'basics',
      title: (row['title'] as String?) ?? '',
      goal: (row['goal'] as String?) ?? '',
      frames: frames,
      codeExample: (row['code_example'] as String?) ?? '',
      question: LessonQuestion(
        text: (question['text'] as String?) ?? '',
        options: [
          for (final o in (question['options'] as List? ?? const [])) '$o',
        ],
        answer: (question['answer'] as num?)?.toInt() ?? 0,
        explanation: (question['explanation'] as String?) ?? '',
      ),
      problemCode: row['problem_code'] as String?,
    );
  }
}
