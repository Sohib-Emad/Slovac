// Screenshots of the visual explanation scenes for visual review: three
// problems from different topics, each in two frames so the state change shows.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/l10n/app_locale.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/problem_statement/presentation/pages/problem_statement_page.dart';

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
          'Cairo-Black'
        ]
      ),
      (
        'IBM Plex Sans Arabic',
        [
          'IBMPlexSansArabic-Regular',
          'IBMPlexSansArabic-Medium',
          'IBMPlexSansArabic-SemiBold',
          'IBMPlexSansArabic-Bold'
        ]
      ),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }
    // Google Fonts family names with their weights, as the theme requests them in buttons.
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

  // (problem code, number of Next presses to reach the frame, shot name)
  const shots = [
    ('1730C', 0, 'dp-start'),
    ('1730C', 4, 'dp-decision'),
    ('1791F', 0, 'graph-start'),
    ('1791F', 3, 'graph-spread'),
    ('1675C', 3, 'grid-filling'),
    ('1675C', 5, 'grid-final'),
    ('1846E', 4, 'greedy-choice'),
    ('1846E', 0, 'visual2-statement-1846E'),
    ('1791F', 3, 'visual2-statement-1791F'),
  ];

  for (final (code, taps, name) in shots) {
    testWidgets('shot visual-$name', (tester) async {
      AppLocale.set('ar');
      tester.view.physicalSize = const Size(1440, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: ProblemStatementPage(
              repository: const FixtureProblemRepository(),
              problemCode: code,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < taps; i++) {
        await tester.tap(find.text('التالي'));
        // Wait for the scene coloring animation to finish so its final state shows.
        await tester.pumpAndSettle();
      }
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/visual-$name.png'),
      );
    });
  }
}
