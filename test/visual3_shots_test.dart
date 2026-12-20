// Screenshots proving language choice and the complete basics: language
// choice at the start of the path, the loops lesson in three languages,
// the basics map split into units, and the dashboard as the first screen after sign-in.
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
import 'package:slovac/features/learning/domain/entities/learning_lesson.dart';
import 'package:slovac/features/learning/presentation/pages/learning_path_page.dart';
import 'package:slovac/features/learning/presentation/pages/lesson_page.dart';

import 'learning_path_test.dart' show FixtureLearningRepository;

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
    String name,
  ) async {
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
    await tester.pump();
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
  }

  testWidgets('shot visual3-language-choice', (tester) async {
    await shot(
      tester,
      LearningPathPage(repository: FixtureLearningRepository()),
      const Size(1440, 1400),
      'visual3-language-choice',
    );
  });

  testWidgets('shot visual3-basics-map', (tester) async {
    await shot(
      tester,
      LearningPathPage(
        repository: FixtureLearningRepository({'intro-io', 'variables'}),
      ),
      const Size(1440, 2600),
      'visual3-basics-map',
    );
  });

  for (final language in ProgrammingLanguage.values) {
    testWidgets('shot visual3-lesson-loops-${language.dbValue}',
        (tester) async {
      await shot(
        tester,
        LessonPage(
          slug: 'loops',
          language: language,
          repository: FixtureLearningRepository(),
        ),
        const Size(1200, 2600),
        'visual3-lesson-loops-${language.dbValue}',
      );
    });
  }

  testWidgets('shot visual3-dashboard-first', (tester) async {
    await shot(
      tester,
      DashboardPage(
        repository: const MockDashboardRepository(),
        learningRepository:
            FixtureLearningRepository({'intro-io', 'variables'}),
      ),
      const Size(1440, 1300),
      'visual3-dashboard-first',
    );
  });
}
