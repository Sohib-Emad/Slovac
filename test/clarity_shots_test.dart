// Screenshots proving the clarity pass: Landing with its message and
// live scene, Dashboard with its next step, and the 1846E workspace with its statement and scene.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/dashboard/data/repositories/mock_dashboard_repository.dart';
import 'package:slovac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:slovac/features/landing/presentation/pages/landing_page.dart';
import 'package:slovac/features/workspace/presentation/pages/workspace_page.dart';

import 'package:slovac/features/learning/presentation/pages/learning_path_page.dart';
import 'package:slovac/features/learning/presentation/pages/lesson_page.dart';
import 'package:slovac/features/onboarding/presentation/pages/onboarding_page.dart';

import 'learning_path_test.dart' show FixtureLearningRepository;
import 'problem_details_test.dart' show FixtureProblemRepository;

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    // Load the project's local fonts so the shots are readable, not blocks.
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
    Duration settle = const Duration(milliseconds: 900),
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
    await tester.pump(settle);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pump();
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
  }

  testWidgets('shot visual2-landing', (tester) async {
    await shot(
      tester,
      const LandingPage(),
      const Size(1440, 1500),
      'visual2-landing',
      // Two seconds so the live scene advances a frame and shows the choice and rejection.
      settle: const Duration(milliseconds: 2300),
    );
  });

  testWidgets('shot visual2-dashboard', (tester) async {
    await shot(
      tester,
      DashboardPage(
        repository: const MockDashboardRepository(),
        learningRepository:
            FixtureLearningRepository({'variables', 'conditions'}),
      ),
      const Size(1440, 1300),
      'visual2-dashboard',
    );
  });

  testWidgets('shot visual2-learning-path', (tester) async {
    await shot(
      tester,
      LearningPathPage(
        repository: FixtureLearningRepository({'variables', 'conditions'}),
      ),
      const Size(1440, 1750),
      'visual2-learning-path',
    );
  });

  testWidgets('shot visual2-lesson-loops', (tester) async {
    await shot(
      tester,
      LessonPage(slug: 'loops', repository: FixtureLearningRepository()),
      const Size(1200, 1500),
      'visual2-lesson-loops',
    );
  });

  testWidgets('shot visual2-onboarding-choice', (tester) async {
    await shot(
      tester,
      const OnboardingPage(),
      const Size(1440, 1200),
      'visual2-onboarding-choice',
    );
  });

  testWidgets('shot visual2-workspace-1846E', (tester) async {
    await shot(
      tester,
      const WorkspacePage(
        problemCode: '1846E',
        statementRepository: FixtureProblemRepository(),
      ),
      const Size(1600, 1500),
      'visual2-workspace-1846E',
    );
  });
}
