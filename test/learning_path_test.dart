// Learning path tests: every lesson is complete with a scene and a
// question, the map shows the stages and starting choices, and the lesson shows its scene and question and saves progress.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/learning/domain/entities/learning_lesson.dart';
import 'package:slovac/features/learning/domain/repositories/learning_repository.dart';
import 'package:slovac/features/learning/presentation/pages/learning_path_page.dart';
import 'package:slovac/features/learning/presentation/pages/lesson_page.dart';
import 'package:slovac/features/problem_statement/domain/entities/problem_statement.dart';
import 'package:slovac/features/problem_statement/presentation/widgets/visual_scene_view.dart';

/// Lesson repository from a fixture file matching the database content,
/// saving completion in memory so progress persistence can be checked.
class FixtureLearningRepository implements LearningRepository {
  FixtureLearningRepository([Set<String>? completed])
      : completed = completed ?? <String>{};

  final Set<String> completed;
  final Map<String, bool> saved = {};
  ProgrammingLanguage language = ProgrammingLanguage.cpp;

  @override
  Future<List<LearningLesson>> getLessons() async {
    final raw = jsonDecode(
      File('test/fixtures/learning_lessons.json').readAsStringSync(),
    ) as List;
    return [
      for (final item in raw)
        _parse((item as Map).map((k, v) => MapEntry('$k', v))),
    ];
  }

  LearningLesson _parse(Map<String, dynamic> row) {
    final question = (row['question'] as Map).map((k, v) => MapEntry('$k', v));
    Map<ProgrammingLanguage, String> byLanguage(String key) {
      final raw = (row[key] as Map).map((k, v) => MapEntry('$k', v));
      return {
        for (final language in ProgrammingLanguage.values)
          language: raw[language.dbValue] as String,
      };
    }

    final explanation =
        (row['explanation'] as Map).map((k, v) => MapEntry('$k', v));
    return LearningLesson(
      slug: row['slug'] as String,
      stage: row['stage'] as String,
      unit: row['unit'] as String,
      title: row['title'] as String,
      goal: row['goal'] as String,
      frames: [
        for (final raw in row['frames'] as List)
          () {
            final frame = (raw as Map).map((k, v) => MapEntry('$k', v));
            final scene =
                (frame['scene'] as Map).map((k, v) => MapEntry('$k', v));
            return ExplanationFrame(
              heading: frame['heading'] as String,
              body: frame['body'] as String,
              scene: VisualScene(kind: scene['kind'] as String, data: scene),
            );
          }(),
      ],
      codeExamples: byLanguage('code_examples'),
      languageNotes: byLanguage('language_notes'),
      explanation: LessonExplanation(
        idea: explanation['idea'] as String,
        walkthrough: [
          for (final item in explanation['walkthrough'] as List) '$item',
        ],
        mistakes: [
          for (final item in explanation['mistakes'] as List) '$item',
        ],
        exercise: explanation['exercise'] as String,
      ),
      question: LessonQuestion(
        text: question['text'] as String,
        options: [for (final o in question['options'] as List) '$o'],
        answer: question['answer'] as int,
        explanation: question['explanation'] as String,
      ),
      practice: row['practice'] == null
          ? null
          : () {
              final practice =
                  (row['practice'] as Map).map((k, v) => MapEntry('$k', v));
              final starters = (practice['starters'] as Map)
                  .map((k, v) => MapEntry('$k', v));
              return LessonPractice(
                task: practice['task'] as String,
                input: practice['input'] as String,
                expectedOutput: practice['expected_output'] as String,
                starters: {
                  for (final language in ProgrammingLanguage.values)
                    language: starters[language.dbValue] as String,
                },
              );
            }(),
      problemCode: row['problem_code'] as String?,
    );
  }

  @override
  Future<Set<String>> getCompletedSlugs() async => completed;

  @override
  Future<void> markCompleted(String slug, {required bool correct}) async {
    saved[slug] = correct;
    completed.add(slug);
  }

  final Map<String, String> practiceSaved = {};

  @override
  Future<void> markPracticeCompleted(String slug,
      {required String code}) async {
    practiceSaved[slug] = code;
    completed.add(slug);
  }

  @override
  Future<ProgrammingLanguage> getPreferredLanguage() async => language;

  @override
  Future<void> setPreferredLanguage(ProgrammingLanguage value) async {
    language = value;
  }
}

Widget _app(Widget page) {
  AppLocale.set('ar');
  return MaterialApp(
    theme: SlovacTheme.light,
    home: Directionality(textDirection: TextDirection.rtl, child: page),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  test('كل درس في المسار كامل: هدف ومشهد وكود وسؤال', () async {
    final lessons = await FixtureLearningRepository().getLessons();
    expect(lessons.length, greaterThanOrEqualTo(17));
    for (final stage in ['basics', 'ds', 'algorithms', 'icpc']) {
      expect(
        lessons.where((l) => l.stage == stage).length,
        greaterThanOrEqualTo(1),
        reason: 'مرحلة $stage بلا دروس',
      );
    }
    for (final lesson in lessons) {
      expect(lesson.goal.length, greaterThan(15), reason: lesson.slug);
      expect(lesson.frames.length, greaterThanOrEqualTo(2),
          reason: lesson.slug);
      for (final frame in lesson.frames) {
        expect(frame.scene, isNotNull, reason: lesson.slug);
        expect(frame.scene!.kind, isNotEmpty, reason: lesson.slug);
        expect(frame.body.length, greaterThan(20), reason: lesson.slug);
      }
      expect(lesson.codeExample.length, greaterThan(20), reason: lesson.slug);
      expect(lesson.question.options.length, 3, reason: lesson.slug);
      expect(lesson.question.answer, inInclusiveRange(0, 2),
          reason: lesson.slug);
    }
    // The required basic lessons really exist, not just empty titles.
    final slugs = lessons.map((l) => l.slug).toSet();
    expect(
      slugs,
      containsAll([
        'loops',
        'arrays',
        'stack',
        'graph',
        'binary-search',
        'dp',
      ]),
    );
  });

  testWidgets('خريطة المسار تعرض المراحل واختيارات البداية والدرس التالي',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(
      LearningPathPage(
        repository: FixtureLearningRepository({'intro-io', 'variables'}),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('أنا مبتدئ: ابدأ من الأساسيات'), findsOneWidget);
    expect(find.textContaining('أنا متقدم: حل مباشرة'), findsOneWidget);
    expect(find.textContaining('أساسيات البرمجة'), findsWidgets);
    expect(find.textContaining('هياكل البيانات'), findsWidgets);
    expect(find.textContaining('الخوارزميات'), findsWidgets);
    expect(find.textContaining('مسائل ICPC'), findsWidgets);
    // The next lesson after completing the first two is data types.
    expect(find.textContaining('درسُك التالي'), findsOneWidget);
    expect(find.textContaining('أنواع البيانات'), findsWidgets);
    expect(find.textContaining('ابدأ درسك التالي'), findsOneWidget);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });

  testWidgets('درس الحلقات يعرض المشهد والسؤال ويحفظ التقدم عند الإجابة',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FixtureLearningRepository();
    await tester.pumpWidget(_app(
      LessonPage(slug: 'loops', repository: repository),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(VisualSceneView), findsOneWidget);
    expect(find.textContaining('شغّل المشهد'), findsOneWidget);
    expect(find.textContaining('جرّب بنفسك'), findsOneWidget);
    // The correct answer: 4 times.
    await tester.tap(find.text('4 مرات'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('صح!'), findsOneWidget);
    expect(repository.saved['loops'], isTrue);
    expect(find.textContaining('تقدمك اتحفظ'), findsOneWidget);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });

  testWidgets('وضع المراجعة السريعة يخفي الكود ويبقي المشهد والسؤال',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(
      LessonPage(
        slug: 'stack',
        review: true,
        repository: FixtureLearningRepository(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('مراجعة سريعة'), findsOneWidget);
    expect(find.byType(VisualSceneView), findsOneWidget);
    expect(find.textContaining('المشهد نفسه ككود'), findsNothing);
    expect(find.textContaining('جرّب بنفسك'), findsOneWidget);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });
}
