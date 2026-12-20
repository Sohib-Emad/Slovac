// Generating screenshots of the upgrades for visual review.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/dashboard/data/repositories/mock_dashboard_repository.dart';
import 'package:slovac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:slovac/features/problem_statement/data/repositories/mock_problem_statement_repository.dart';
import 'package:slovac/features/problem_statement/presentation/pages/problem_statement_page.dart';
import 'package:slovac/features/race/presentation/pages/race_page.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';
import 'package:slovac/features/problem_statement/domain/entities/problem_statement.dart';
import 'package:slovac/features/problem_statement/domain/repositories/problem_statement_repository.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  final shots = <String, Widget>{
    'visual-explanation': const ProblemStatementPage(
      repository: MockProblemStatementRepository(),
    ),
    'editor-guide': const WorkspacePage(),
    'ghost-race': const RacePage(),
  };
  for (final e in shots.entries) {
    testWidgets('shot ${e.key}', (tester) async {
      AppLocale.set('ar');
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home:
              Directionality(textDirection: TextDirection.rtl, child: e.value),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/upgrade-${e.key}.png'),
      );
    });
  }
  testWidgets('shot english-dashboard', (tester) async {
    AppLocale.set('en');
    addTearDown(() => AppLocale.set('ar'));
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const Directionality(
          textDirection: TextDirection.ltr,
          child: DashboardPage(repository: MockDashboardRepository()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/upgrade-english.png'),
    );
  });

  // Explanations of two different problems with genuinely different content.
  for (final code in ['1730C', '1791F']) {
    testWidgets('shot statement-$code', (tester) async {
      AppLocale.set('ar');
      tester.view.physicalSize = const Size(1440, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: ProblemStatementPage(
              repository: const _DistinctStatementRepository(),
              problemCode: code,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/upgrade-statement-$code.png'),
      );
    });
  }

  // A race actually running, with the ghost typing beside the student's editor.
  testWidgets('shot race-running', (tester) async {
    AppLocale.set('ar');
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: RacePage(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('ابدأ السباق').last);
    // A 3-second countdown, then a few seconds of ghost typing.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 4));
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/upgrade-race-running.png'),
    );
  });
}

/// Explanation repository with different content per problem, for screenshots only.
class _DistinctStatementRepository implements ProblemStatementRepository {
  const _DistinctStatementRepository();

  @override
  Future<ProblemStatement> getStatement(String problemId) async {
    final graphs = problemId == '1791F';
    return ProblemStatement(
      title: graphs ? 'مكونات متصلة' : 'أكبر مجموع من غير تجاور',
      description: graphs
          ? 'عندك رسم غير موجّه، احسب عدد المكونات المتصلة وحجم كل مكون.'
          : 'عندك مصفوفة، اختر عناصر غير متجاورة بأكبر مجموع ممكن.',
      codeLabel: problemId,
      rating: graphs ? 1791 : 1730,
      timeLimit: '2s',
      memoryLimit: '256MB',
      tags: [graphs ? 'Graphs' : 'DP'],
      inputSpec: '',
      steps: [
        for (final title in [
          'معنى النص',
          'تحويله لموديل',
          'ليه الطريقة دي؟',
          'التنفيذ',
        ])
          ExplanationStep(
            title: title,
            frames: [
              ExplanationFrame(
                heading: title,
                body: graphs
                    ? 'شرح $title لمسألة المكونات: البحث من عقدة بيكتشف كل اللي يوصلها.'
                    : 'شرح $title لمسألة أكبر مجموع: قرار كل عنصر تاخده ولا تتخطاه.',
              ),
            ],
          ),
      ],
      referenceCode: graphs
          ? '// BFS من كل عقدة غير مُزارة'
          : '// dp[i] = max(dp[i-1], dp[i-2] + a[i-1])',
      mistakes: const [CommonMistake(text: 'خطأ شائع', result: 'WA')],
      quickRule: '',
    );
  }
}
