// اختبارات عرض لشاشات عبد الباقي الثلاث بمقاس Figma ومقاس هاتف.
//
// الهدف التأكد أن كل شاشة تُبنى وتعرض محتواها الأساسي دون أخطاء
// تخطيط (مثل فيض المحتوى) على المقاسين، لا مطابقة بكسلات التصميم.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/problem_statement/presentation/pages/problem_statement_page.dart';
import 'package:slovac/features/problems/presentation/pages/problems_page.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';

/// يبني تطبيق اختبار عربي RTL بثيم Slovac حول الشاشة المطلوبة.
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

/// يعرض الشاشة بمقاس معيّن وينتظر اكتمال تحميل بياناتها التجريبية.
Future<void> _pumpAt(WidgetTester tester, Widget page, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(page));
  // إتاحة فرصة لمستقبلات البيانات التجريبية حتى تكتمل وتُعرض.
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  setUpAll(() {
    // منع جلب الخطوط من الشبكة أثناء الاختبارات؛ تُستخدم خطوط بديلة.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  // مقاس فريمات Figma للديسكتوب ومقاس هاتف شائع للتجاوب.
  const desktop = Size(1440, 1024);
  const phone = Size(390, 844);

  testWidgets('شاشة المسائل تعرض الجدول على الديسكتوب', (tester) async {
    await _pumpAt(tester, const ProblemsPage(), desktop);
    expect(find.text('المسائل'), findsWidgets);
    expect(find.text('أقل وقت للوصول'), findsOneWidget);
    expect(find.text('قسمة عادلة'), findsOneWidget);
    expect(find.text('الشرح'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('شاشة المسائل تعمل على الهاتف دون فيض', (tester) async {
    await _pumpAt(tester, const ProblemsPage(), phone);
    expect(find.text('أقل وقت للوصول'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('شاشة نص المسألة تعرض الخطوات والمسرح', (tester) async {
    await _pumpAt(tester, const ProblemStatementPage(), desktop);
    expect(find.text('أقل وقت للوصول'), findsWidgets);
    expect(find.text('الشرح في أربع خطوات'), findsOneWidget);
    expect(find.text('معنى النص'), findsWidgets);
    expect(find.text('شغّل'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('شاشة نص المسألة تعمل على الهاتف دون فيض', (tester) async {
    await _pumpAt(tester, const ProblemStatementPage(), phone);
    expect(find.text('الشرح في أربع خطوات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('مساحة الكود تعرض الأعمدة الثلاثة على الديسكتوب', (tester) async {
    await _pumpAt(tester, const WorkspacePage(), desktop);
    expect(find.text('مساحة الكود'), findsWidgets);
    expect(find.text('حالة الچاج'), findsOneWidget);
    expect(find.text('جاهز'), findsOneWidget);
    expect(find.text('تلميح 1 — مقفول'), findsOneWidget);
    expect(find.text('مثال ١'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('مساحة الكود تعمل على الهاتف دون فيض', (tester) async {
    await _pumpAt(tester, const WorkspacePage(), phone);
    expect(find.text('مساحة الكود'), findsWidgets);
    expect(find.text('حالة الچاج'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
