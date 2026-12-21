// Learning-path lessons and user progress from Supabase.
//
// Lessons are readable by everyone and not written from the client, and progress is in the
// lesson_progress table with an owner-only RLS policy: each user sees and writes
// only their own progress. No mock content on network failure; the error reaches the screen.

import '../../../../core/supabase/supabase_config.dart';
import '../../../problem_statement/domain/entities/problem_statement.dart';
import '../../domain/entities/learning_lesson.dart';
import '../../domain/repositories/learning_repository.dart';

/// Real learning-path source backed only by the database.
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
          'slug, stage, unit, title, goal, frames, code_example, '
          'code_examples, language_notes, explanation, question, practice, '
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
    // Upsert on the composite key: redoing a lesson updates its result instead of duplicating it.
    await SupabaseConfig.client.from('lesson_progress').upsert({
      'user_id': userId,
      'lesson_slug': slug,
      'status': 'completed',
      'score': correct ? 1 : 0,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> markPracticeCompleted(String slug,
      {required String code}) async {
    if (!SupabaseConfig.isReady) {
      throw StateError('الباكاند غير مهيأ');
    }
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('سجّل دخولك لحفظ تقدمك');
    }
    // Upsert on the composite key: practice completion is saved with the lesson progress.
    await SupabaseConfig.client.from('lesson_progress').upsert({
      'user_id': userId,
      'lesson_slug': slug,
      'status': 'completed',
      'practice_completed': true,
      'practice_code': code,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<ProgrammingLanguage> getPreferredLanguage() async {
    if (!SupabaseConfig.isReady || !SupabaseConfig.isSignedIn) {
      return ProgrammingLanguage.cpp;
    }
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId == null) return ProgrammingLanguage.cpp;
    final row = await SupabaseConfig.client
        .from('profiles')
        .select('preferred_language')
        .eq('id', userId)
        .maybeSingle();
    return ProgrammingLanguage.fromDb(row?['preferred_language'] as String?);
  }

  @override
  Future<void> setPreferredLanguage(ProgrammingLanguage language) async {
    if (!SupabaseConfig.isReady) {
      throw StateError('الباكاند غير مهيأ');
    }
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('سجّل دخولك لحفظ لغتك المختارة');
    }
    // RLS policy on profiles is owner-only: each user edits only their own profile.
    await SupabaseConfig.client
        .from('profiles')
        .update({'preferred_language': language.dbValue}).eq('id', userId);
  }

  // Converts a lesson row from the database into a screen entity.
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
    final codeExamples = <ProgrammingLanguage, String>{};
    final rawCode = ((row['code_examples'] as Map?) ?? const {})
        .map((k, v) => MapEntry('$k', v));
    for (final language in ProgrammingLanguage.values) {
      final code = rawCode[language.dbValue] as String?;
      if (code != null && code.isNotEmpty) codeExamples[language] = code;
    }
    if (codeExamples.isEmpty) {
      codeExamples[ProgrammingLanguage.cpp] =
          (row['code_example'] as String?) ?? '';
    }
    final languageNotes = <ProgrammingLanguage, String>{};
    final rawNotes = ((row['language_notes'] as Map?) ?? const {})
        .map((k, v) => MapEntry('$k', v));
    for (final language in ProgrammingLanguage.values) {
      final note = rawNotes[language.dbValue] as String?;
      if (note != null && note.isNotEmpty) languageNotes[language] = note;
    }
    final rawExplanation = ((row['explanation'] as Map?) ?? const {})
        .map((k, v) => MapEntry('$k', v));
    List<String> stringsOf(String key) => [
          for (final item in (rawExplanation[key] as List? ?? const []))
            '$item',
        ];
    final rawPractice = ((row['practice'] as Map?) ?? const {})
        .map((k, v) => MapEntry('$k', v));
    final rawStarters = ((rawPractice['starters'] as Map?) ?? const {})
        .map((k, v) => MapEntry('$k', v));
    // A partial practice record (no task or no expected output) is
    // treated as no record, so the lesson opens free practice
    // instead of an empty card with a fake expected output.
    final practice = rawPractice.isEmpty ||
            ((rawPractice['task'] as String?) ?? '').trim().isEmpty ||
            ((rawPractice['expected_output'] as String?) ?? '').trim().isEmpty
        ? null
        : LessonPractice(
            task: (rawPractice['task'] as String?) ?? '',
            input: (rawPractice['input'] as String?) ?? '',
            expectedOutput: (rawPractice['expected_output'] as String?) ?? '',
            starters: {
              for (final language in ProgrammingLanguage.values)
                if (rawStarters[language.dbValue] is String)
                  language: rawStarters[language.dbValue] as String,
            },
          );
    return LearningLesson(
      slug: row['slug'] as String,
      stage: (row['stage'] as String?) ?? 'basics',
      unit: (row['unit'] as String?) ?? '',
      title: (row['title'] as String?) ?? '',
      goal: (row['goal'] as String?) ?? '',
      frames: frames,
      codeExamples: codeExamples,
      languageNotes: languageNotes,
      explanation: LessonExplanation(
        idea: (rawExplanation['idea'] as String?) ?? '',
        walkthrough: stringsOf('walkthrough'),
        mistakes: stringsOf('mistakes'),
        exercise: (rawExplanation['exercise'] as String?) ?? '',
      ),
      question: LessonQuestion(
        text: (question['text'] as String?) ?? '',
        options: [
          for (final o in (question['options'] as List? ?? const [])) '$o',
        ],
        answer: (question['answer'] as num?)?.toInt() ?? 0,
        explanation: (question['explanation'] as String?) ?? '',
      ),
      practice: practice,
      problemCode: row['problem_code'] as String?,
    );
  }
}
