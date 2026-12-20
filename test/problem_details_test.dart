// Tests for the full problem statements and code workspace after the
// fix for Sohib's rejection: each of the twelve problems has a statement,
// an explained example, constraints, hints, and its own template, and the workspace shows the statement and the real scene, not a description of it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/problem_statement/data/repositories/supabase_problem_statement_repository.dart';
import 'package:slovac/features/problem_statement/domain/entities/problem_statement.dart';
import 'package:slovac/features/problem_statement/domain/repositories/problem_statement_repository.dart';
import 'package:slovac/features/problem_statement/presentation/pages/problem_statement_page.dart';
import 'package:slovac/features/problem_statement/presentation/widgets/visual_scene_view.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';

/// Problem data exactly as stored in the database (the test copy).
Map<String, dynamic> _details() {
  final raw = File('test/fixtures/problem_details.json').readAsStringSync();
  return jsonDecode(raw) as Map<String, dynamic>;
}

/// Repository combining the full problem statement and its scenes, as in the database.
class FixtureProblemRepository implements ProblemStatementRepository {
  const FixtureProblemRepository();

  static const titles = {
    '1730C': ('أكبر مجموع من غير تجاور', 'DP'),
    '1791F': ('مكونات متصلة', 'Graphs'),
    '1846E': ('اختيار الأنشطة', 'Greedy'),
    '1675C': ('عدّ الطرق', 'DP'),
    '1705E': ('أقصر دورة', 'Graphs'),
    '1741B': ('تقسيم المصفوفة', 'Math'),
    '1805C': ('قطر الشجرة', 'Trees'),
    '1715B': ('أطول بادئة مكررة', 'Strings'),
    '1690D': ('وسيط متحرك', 'Data Structures'),
    '1731B': ('أقل سرعة كافية', 'Binary Search'),
    '1790E': ('حقيبة الظهر', 'DP'),
    '1829G': ('تغطية النقاط', 'Greedy'),
  };

  @override
  Future<ProblemStatement> getStatement(String problemId) async {
    final details = _details()[problemId] as Map<String, dynamic>;
    final scenesRaw =
        File('test/fixtures/visual_scenes.json').readAsStringSync();
    final scenes = jsonDecode(scenesRaw) as Map<String, dynamic>;
    final (title, topic) = titles[problemId]!;
    return ProblemStatement(
      title: title,
      description: details['statement'] as String,
      codeLabel: problemId,
      rating: 1700,
      timeLimit: '2s',
      memoryLimit: '256MB',
      tags: [topic],
      inputSpec: details['input'] as String,
      outputSpec: details['output'] as String,
      sampleInput: details['sample_in'] as String,
      sampleOutput: details['sample_out'] as String,
      sampleExplanation: details['sample_expl'] as String,
      constraints: details['constraints'] as String,
      hints: [for (final h in details['hints'] as List) '$h'],
      starterCpp: details['starter_cpp'] as String,
      starterPython: details['starter_py'] as String,
      starterJava: details['starter_java'] as String,
      solutionCpp: details['solution_cpp'] as String,
      solutionPython: details['solution_py'] as String,
      solutionJava: details['solution_java'] as String,
      steps: parseVisualSteps(scenes[problemId]),
      referenceCode: details['starter_cpp'] as String,
      mistakes: const [CommonMistake(text: 'خطأ شائع', result: 'WA')],
      quickRule: '',
    );
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('كل مسألة لها نص كامل ومثال مشروح وقيود وتلميحات وقالب خاص', () {
    final details = _details();
    expect(details.keys.toSet(), FixtureProblemRepository.titles.keys.toSet());
    for (final entry in details.entries) {
      final d = entry.value as Map<String, dynamic>;
      for (final field in [
        'statement',
        'input',
        'output',
        'sample_in',
        'sample_out',
        'sample_expl',
        'constraints',
        'starter_cpp',
        'starter_py',
        'solution_cpp',
        'solution_py',
        'starter_java',
        'solution_java',
      ]) {
        expect(
          (d[field] as String).trim().length,
          greaterThan(field.startsWith('sample_') ? 0 : 10),
          reason: '${entry.key} حقل $field موجود وحقيقي',
        );
      }
      expect((d['hints'] as List).length, 4,
          reason: '${entry.key} أربعة تلميحات');
      // The template actually reads the problem's input and has no generic TODO.
      expect(d['starter_cpp'], contains('cin'),
          reason: '${entry.key} قالب C++ يقرأ المدخلات');
      expect(d['starter_cpp'], isNot(contains('TODO')));
      expect(d['starter_py'], contains('sys.stdin'));
      // The template is a skeleton, not a full solution: the solution step is left as a 'write here' comment.
      expect(d['starter_cpp'], contains('اكتب هنا'),
          reason: '${entry.key} القالب يترك خطوة الحل للطالب');
      expect(d['solution_cpp'], isNot(contains('اكتب هنا')));
    }
    // The problem templates genuinely differ, not one repeated template, in C++ and Java.
    final starters = {
      for (final d in details.values)
        (d as Map<String, dynamic>)['starter_cpp'] as String,
    };
    expect(starters.length, 12);
    final javaStarters = {
      for (final d in details.values)
        (d as Map<String, dynamic>)['starter_java'] as String,
    };
    expect(javaStarters.length, 12);
    final javaSolutions = {
      for (final d in details.values)
        (d as Map<String, dynamic>)['solution_java'] as String,
    };
    expect(javaSolutions.length, 12);
    // The Java solution for the point-covering problem is greedy, not a DP solution.
    final cover = details['1829G'] as Map<String, dynamic>;
    expect(cover['solution_java'], contains('coverUntil'));
    expect(cover['solution_java'], isNot(contains('dp[')));
  });

  testWidgets('شاشة مسألة 1846E تعرض النص الكامل والمثال والقيود والمشهد',
      (tester) async {
    AppLocale.set('ar');
    tester.view.physicalSize = const Size(1440, 1500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: ProblemStatementPage(
            repository: FixtureProblemRepository(),
            problemCode: '1846E',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('اختيار الأنشطة'), findsWidgets);
    expect(find.text('المطلوب'), findsWidgets);
    expect(find.text('صيغة الإدخال'), findsOneWidget);
    expect(find.text('صيغة الإخراج'), findsOneWidget);
    expect(find.textContaining('ليه الناتج كده؟'), findsOneWidget);
    expect(find.text('القيود'), findsOneWidget);
    expect(find.byType(VisualSceneView), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });

  testWidgets('مساحة كود 1846E فيها النص والمشهد والقالب والعدّاد الصحيح',
      (tester) async {
    AppLocale.set('ar');
    tester.view.physicalSize = const Size(1600, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: WorkspacePage(
            problemCode: '1846E',
            statementRepository: FixtureProblemRepository(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The problem's real statement, not a generic sentence.
    expect(find.textContaining('نشاطان يتعارضان'), findsOneWidget);
    expect(find.textContaining('ارجع للشرح البصري لو نسيت'), findsNothing);
    // The graphic scene itself inside the workspace, with navigation between its frames.
    expect(find.byType(VisualSceneView), findsOneWidget);
    expect(find.text('شغّل المشهد'), findsOneWidget);
    expect(find.text('افتح الشرح الكامل'), findsOneWidget);
    // The hint counter in its correct order, and locked hints do not reveal their text.
    expect(find.text('0 من 4'), findsOneWidget);
    expect(find.textContaining('التلميح مقفول'), findsWidgets);
    // The editor template is specific to the activities: their variables and their ordering by end time.
    expect(find.textContaining('activities'), findsWidgets);
    expect(find.textContaining('last_end'), findsWidgets);
    expect(find.textContaining('TODO'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });
}
