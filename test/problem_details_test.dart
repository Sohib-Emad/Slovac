// اختبارات نصوص المسائل الكاملة ومساحة الكود بعد إصلاح رفض صهيب:
// كل مسألة من الاثنتي عشرة لها نص ومثال مشروح وقيود وتلميحات وقالب
// خاص، ومساحة الكود تعرض النص والمشهد الحقيقي لا وصفًا له.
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

/// بيانات المسائل كما هي مخزنة في قاعدة البيانات (نسخة التيست).
Map<String, dynamic> _details() {
  final raw = File('test/fixtures/problem_details.json').readAsStringSync();
  return jsonDecode(raw) as Map<String, dynamic>;
}

/// مستودع يجمع نص المسألة الكامل ومشاهدها كما في قاعدة البيانات.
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
      solutionCpp: details['solution_cpp'] as String,
      solutionPython: details['solution_py'] as String,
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
      ]) {
        expect(
          (d[field] as String).trim().length,
          greaterThan(field.startsWith('sample_') ? 0 : 10),
          reason: '${entry.key} حقل $field موجود وحقيقي',
        );
      }
      expect((d['hints'] as List).length, 4,
          reason: '${entry.key} أربعة تلميحات');
      // القالب يقرأ مدخلات المسألة فعلًا ولا يحتوي TODO عامًا.
      expect(d['starter_cpp'], contains('cin'),
          reason: '${entry.key} قالب C++ يقرأ المدخلات');
      expect(d['starter_cpp'], isNot(contains('TODO')));
      expect(d['starter_py'], contains('sys.stdin'));
      // القالب هيكل لا حل كامل: خطوة الحل متروكة بتعليق «اكتب هنا».
      expect(d['starter_cpp'], contains('اكتب هنا'),
          reason: '${entry.key} القالب يترك خطوة الحل للطالب');
      expect(d['solution_cpp'], isNot(contains('اكتب هنا')));
    }
    // قوالب المسائل مختلفة فعلًا لا قالب واحد مكرر.
    final starters = {
      for (final d in details.values)
        (d as Map<String, dynamic>)['starter_cpp'] as String,
    };
    expect(starters.length, 12);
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
    // النص الحقيقي للمسألة لا جملة عامة.
    expect(find.textContaining('نشاطان يتعارضان'), findsOneWidget);
    expect(find.textContaining('ارجع للشرح البصري لو نسيت'), findsNothing);
    // المشهد الجرافيكي نفسه داخل المساحة مع تنقل بين إطاراته.
    expect(find.byType(VisualSceneView), findsOneWidget);
    expect(find.text('شغّل المشهد'), findsOneWidget);
    expect(find.text('افتح الشرح الكامل'), findsOneWidget);
    // عدّاد التلميحات بترتيبه الصحيح، والمقفول لا يكشف نصه.
    expect(find.text('0 من 4'), findsOneWidget);
    expect(find.textContaining('التلميح مقفول'), findsWidgets);
    // قالب المحرر خاص بالأنشطة: متغيراتها وترتيبها بالنهاية.
    expect(find.textContaining('activities'), findsWidgets);
    expect(find.textContaining('last_end'), findsWidgets);
    expect(find.textContaining('TODO'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });
}
