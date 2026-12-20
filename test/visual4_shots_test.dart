// Screenshots proving the real judge and hands-on practice inside the lesson.
// A mock repository returning realistic judge results without hitting the network in the test.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/learning/presentation/pages/lesson_page.dart';
import 'package:slovac/features/workspace/domain/entities/workspace_result.dart';
import 'package:slovac/features/workspace/domain/repositories/workspace_repository.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';

import 'learning_path_test.dart' show FixtureLearningRepository;
import 'problem_details_test.dart' show FixtureProblemRepository;

/// Mock judge repository for the shots: a successful Run, and Submit giving AC or WA per the flag.
class _FakeJudgeRepository implements WorkspaceRepository {
  _FakeJudgeRepository(this.accept);

  final bool accept;

  @override
  Future<WorkspaceResult> runSamples(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async =>
      const WorkspaceResult(
        accepted: true,
        output: 'الناتج مطابق للمثال: 3',
        time: '3 ms',
        memory: '—',
        verdict: 'RUN',
        runtimeMs: 3,
      );

  @override
  Future<WorkspaceResult> runCustom(
    String code,
    String language,
    String input, {
    String problemCode = '1730C',
  }) =>
      runSamples(code, language, problemCode: problemCode);

  @override
  Future<WorkspaceResult> submit(
    String code,
    String language, {
    String problemCode = '1730C',
  }) async =>
      accept
          ? const WorkspaceResult(
              accepted: true,
              output: 'Accepted — كل حالات الاختبار ناجحة',
              time: '12 ms',
              memory: '—',
              verdict: 'AC',
              passedTests: 4,
              totalTests: 4,
              runtimeMs: 12,
            )
          : const WorkspaceResult(
              accepted: false,
              output: 'Wrong Answer — نجحت حالة من 4',
              time: '9 ms',
              memory: '—',
              verdict: 'WA',
              passedTests: 1,
              totalTests: 4,
              runtimeMs: 9,
            );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    for (final (family, files) in [
      (
        'Cairo',
        [
          'Cairo-Regular',
          'Cairo-SemiBold',
          'Cairo-Bold',
          'Cairo-ExtraBold',
          'Cairo-Black',
        ],
      ),
      (
        'IBM Plex Sans Arabic',
        [
          'IBMPlexSansArabic-Regular',
          'IBMPlexSansArabic-Medium',
          'IBMPlexSansArabic-SemiBold',
          'IBMPlexSansArabic-Bold',
        ],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }
    for (final (family, file) in [
      ('monospace', 'Cairo-Regular'),
      ('Cairo_regular', 'Cairo-Regular'),
      ('Cairo_bold', 'Cairo-Bold'),
      ('Cairo_extrabold', 'Cairo-ExtraBold'),
      ('IBMPlexSansArabic_regular', 'IBMPlexSansArabic-Regular'),
      ('IBMPlexSansArabic_medium', 'IBMPlexSansArabic-Medium'),
      ('IBMPlexSansArabic_semibold', 'IBMPlexSansArabic-SemiBold'),
      ('IBMPlexSansArabic_bold', 'IBMPlexSansArabic-Bold'),
    ]) {
      final loader = FontLoader(family);
      final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }
  });

  Future<void> shot(
    WidgetTester tester,
    Widget page,
    Size size,
    String name, {
    Future<void> Function(WidgetTester)? act,
  }) async {
    AppLocale.set('ar');
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: page,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 800));
    if (act != null) await act(tester);
    await tester.pump();
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
    // Flush the Accepted celebration timer so it is not left pending after the test.
    await tester.pump(const Duration(seconds: 3));
  }

  testWidgets('shot visual4-run', (tester) async {
    await shot(
      tester,
      WorkspacePage(
        problemCode: '1846E',
        statementRepository: const FixtureProblemRepository(),
        workspaceRepository: _FakeJudgeRepository(true),
      ),
      const Size(1600, 1500),
      'visual4-run',
      act: (tester) async {
        await tester.tap(find.text('Run'));
        await tester.pump(const Duration(milliseconds: 600));
      },
    );
  });

  testWidgets('shot visual4-ac', (tester) async {
    await shot(
      tester,
      WorkspacePage(
        problemCode: '1846E',
        statementRepository: const FixtureProblemRepository(),
        workspaceRepository: _FakeJudgeRepository(true),
      ),
      const Size(1600, 1500),
      'visual4-ac',
      act: (tester) async {
        await tester.tap(find.text('Submit'));
        await tester.pump(const Duration(milliseconds: 600));
      },
    );
  });

  testWidgets('shot visual4-wa', (tester) async {
    await shot(
      tester,
      WorkspacePage(
        problemCode: '1846E',
        statementRepository: const FixtureProblemRepository(),
        workspaceRepository: _FakeJudgeRepository(false),
      ),
      const Size(1600, 1500),
      'visual4-wa',
      act: (tester) async {
        await tester.tap(find.text('Submit'));
        await tester.pump(const Duration(milliseconds: 600));
      },
    );
  });

  testWidgets('shot visual4-lesson-practice', (tester) async {
    await shot(
      tester,
      LessonPage(slug: 'loops', repository: FixtureLearningRepository()),
      const Size(1200, 2600),
      'visual4-lesson-practice',
    );
  });
}
