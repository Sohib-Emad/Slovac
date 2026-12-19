// تيستات اختيار لغة البرمجة واكتمال الأساسيات والروت الافتراضي:
// اللغة تغيّر كود الدرس فعليًا وتُحفظ، والأساسيات كاملة في وحدات
// مرتبة بشرح وافٍ، والموقع يفتح على لوحة التحكم بعد تسجيل الدخول.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/learning/domain/entities/learning_lesson.dart';
import 'package:slovac/features/learning/presentation/pages/learning_path_page.dart';
import 'package:slovac/features/learning/presentation/pages/lesson_page.dart';
import 'package:slovac/features/splash/presentation/pages/splash_page.dart';

import 'learning_path_test.dart' show FixtureLearningRepository;

Widget _app(Widget page) {
  AppLocale.set('ar');
  return MaterialApp(
    theme: SlovacTheme.light,
    home: Directionality(textDirection: TextDirection.rtl, child: page),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('الأساسيات كاملة في وحدات مرتبة وكل درس بثلاث لغات وشرح وافٍ',
      () async {
    final lessons = await FixtureLearningRepository().getLessons();
    final basics = lessons.where((l) => l.stage == 'basics').toList();
    expect(basics.length, greaterThanOrEqualTo(14));
    expect(
      basics.map((l) => l.slug),
      containsAll([
        'intro-io',
        'variables',
        'data-types',
        'operators',
        'conditions',
        'loops',
        'while-loops',
        'arrays',
        'strings',
        'vectors-lists',
        'matrices',
        'functions',
        'recursion',
        'complexity',
        'math-basics',
      ]),
    );
    // الوحدات أربع ومرتبة بظهور دروسها.
    final units = <String>[];
    for (final lesson in basics) {
      if (!units.contains(lesson.unit)) units.add(lesson.unit);
    }
    expect(units.length, 4);
    for (final lesson in lessons) {
      // كود مختلف فعليًا بكل لغة، وملاحظة صياغة لكل لغة.
      final codes = lesson.codeExamples.values.toSet();
      expect(lesson.codeExamples.length, 3, reason: lesson.slug);
      expect(codes.length, 3, reason: lesson.slug);
      for (final language in ProgrammingLanguage.values) {
        expect(lesson.noteFor(language).length, greaterThan(30),
            reason: '${lesson.slug} ${language.dbValue}');
      }
      // شرح وافٍ: فكرة وتتبع وأخطاء وتمرين، لا جمل مبهمة.
      expect(lesson.explanation.idea.length, greaterThan(80),
          reason: lesson.slug);
      expect(lesson.explanation.walkthrough.length,
          greaterThanOrEqualTo(3),
          reason: lesson.slug);
      expect(lesson.explanation.mistakes.length, greaterThanOrEqualTo(3),
          reason: lesson.slug);
      expect(lesson.explanation.exercise.length, greaterThan(30),
          reason: lesson.slug);
      expect(lesson.frames.length, greaterThanOrEqualTo(2),
          reason: lesson.slug);
    }
  });

  testWidgets('اختيار اللغة في أول المسار يُحفظ ويظهر في الدرس',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FixtureLearningRepository();
    await tester.pumpWidget(_app(LearningPathPage(repository: repository)));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('اختر لغة البرمجة أولًا'), findsOneWidget);
    await tester.tap(find.text('Python').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(repository.language, ProgrammingLanguage.python);
    expect(find.textContaining('اختيارك الحالي'), findsOneWidget);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });

  testWidgets('درس الحلقات يعرض كودًا مختلفًا بكل لغة', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FixtureLearningRepository();
    await tester.pumpWidget(_app(
      LessonPage(slug: 'loops', repository: repository),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    // الافتراضي C++: حلقة for بمؤشر وفواصل منقوطة.
    expect(find.textContaining('for (int i = 0'), findsOneWidget);
    expect(find.textContaining('الشرح بالتفصيل'), findsOneWidget);
    await tester.tap(find.text('Python').first);
    await tester.pump(const Duration(milliseconds: 300));
    // Python: مرور على العناصر مباشرة بلا مؤشر.
    expect(find.textContaining('for x in a:'), findsOneWidget);
    expect(repository.language, ProgrammingLanguage.python);
    await tester.tap(find.text('Java').first);
    await tester.pump(const Duration(milliseconds: 300));
    // Java: طول المصفوفة a.length وطباعة System.out.
    expect(find.textContaining('a.length'), findsWidgets);
    expect(find.textContaining('System.out.println'), findsOneWidget);
    expect(repository.language, ProgrammingLanguage.java);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });

  testWidgets('المسجل دخوله يفتح على لوحة التحكم لا مسار التعليم',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    AppLocale.set('ar');
    final router = GoRouter(
      initialLocation: AppRoutes.splash,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, __) => const SplashPage(signedInOverride: true),
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (_, __) => const Scaffold(body: Text('لوحة التحكم')),
        ),
        GoRoute(
          path: AppRoutes.landing,
          builder: (_, __) => const Scaffold(body: Text('الهبوط')),
        ),
        GoRoute(
          path: AppRoutes.learning,
          builder: (_, __) => const Scaffold(body: Text('مسار التعليم')),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(theme: SlovacTheme.light, routerConfig: router),
    );
    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump();
    expect(find.text('لوحة التحكم'), findsOneWidget);
    expect(find.text('مسار التعليم'), findsNothing);
    await tester.runAsync(() => GoogleFonts.pendingFonts());
  });
}
