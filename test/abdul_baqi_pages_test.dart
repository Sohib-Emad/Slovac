// Widget tests for Abdul Baqi's three screens at the Figma size and a phone size.
//
// The goal is to verify that each screen builds and shows its main
// content without layout errors (such as overflow) at both sizes, not pixel-matching the design.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/problem_statement/presentation/pages/problem_statement_page.dart';
import 'package:slovac/features/problems/presentation/pages/problems_page.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';
import 'package:slovac/features/problems/data/repositories/mock_problems_repository.dart';
import 'package:slovac/features/problem_statement/data/repositories/mock_problem_statement_repository.dart';

/// Builds an Arabic RTL test app with the Slovac theme around the given screen.
Widget _app(Widget page) {
  return MaterialApp(
    theme: SlovacTheme.light,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: page,
  );
}

/// Renders the screen at the given size and waits for its mock data to load.
Future<void> _pumpAt(WidgetTester tester, Widget page, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(page));
  // Give the mock data futures a chance to complete and be displayed.
  await tester.pump(const Duration(milliseconds: 100));
  // Wait for Google Fonts to finish loading, then draw one final frame;
  // otherwise the system-fonts-changed message arrives after the screen
  // is closed and the test fails with 'animation still running after dispose'.
  await tester.runAsync(() => GoogleFonts.pendingFonts());
  await tester.pump();
}

void main() {
  setUpAll(() {
    // Prevent fetching fonts from the network during tests; fallback fonts are used.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  // The Figma desktop frame size and a common phone size for responsiveness.
  const desktop = Size(1440, 1024);
  const phone = Size(390, 844);

  testWidgets('شاشة المسائل تعرض الجدول على الديسكتوب', (tester) async {
    await _pumpAt(
      tester,
      const ProblemsPage(repository: MockProblemsRepository()),
      desktop,
    );
    expect(find.text('المسائل'), findsWidgets);
    expect(find.text('أقصر طريق في الشبكة'), findsOneWidget);
    expect(find.text('تقسيم المصفوفة'), findsOneWidget);
    expect(find.text('مقترح لك اليوم'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('شاشة المسائل تعمل على الهاتف دون فيض', (tester) async {
    await _pumpAt(
      tester,
      const ProblemsPage(repository: MockProblemsRepository()),
      phone,
    );
    expect(find.text('أقصر طريق في الشبكة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('شاشة نص المسألة تعرض الخطوات والمسرح', (tester) async {
    await _pumpAt(
      tester,
      const ProblemStatementPage(
        repository: MockProblemStatementRepository(),
      ),
      desktop,
    );
    expect(find.text('شرح المسألة'), findsWidgets);
    expect(find.text('الشرح البصري'), findsWidgets);
    expect(find.text('معنى النص'), findsWidgets);
    expect(find.text('خطوة 1 من 4'), findsOneWidget);
    expect(find.text('أخطاء شائعة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('شاشة نص المسألة تعمل على الهاتف دون فيض', (tester) async {
    await _pumpAt(
      tester,
      const ProblemStatementPage(
        repository: MockProblemStatementRepository(),
      ),
      phone,
    );
    expect(find.text('الشرح البصري'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('مساحة الكود تعرض الأعمدة الثلاثة على الديسكتوب', (tester) async {
    await _pumpAt(
      tester,
      const WorkspacePage(
        statementRepository: MockProblemStatementRepository(),
      ),
      desktop,
    );
    expect(find.text('التلميحات'), findsOneWidget);
    expect(find.text('حالة الحكم الحقيقي'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('0 من 4'), findsOneWidget);
    expect(find.text('مثال'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('مساحة الكود تعمل على الهاتف دون فيض', (tester) async {
    await _pumpAt(tester, const WorkspacePage(), phone);
    expect(find.text('حالة الحكم الحقيقي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
