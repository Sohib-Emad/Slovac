// Temporary test to generate screenshots of Miron's three screens for
// visual review against the Figma frames, at the frame and phone sizes.
// Run it with --update-goldens and delete it before pushing; it is not
// relied on as a permanent test.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/analysis/presentation/pages/analysis_page.dart';
import 'package:slovac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:slovac/features/race/presentation/pages/race_page.dart';
import 'package:slovac/features/dashboard/data/repositories/mock_dashboard_repository.dart';
import 'package:slovac/features/analysis/data/repositories/mock_analysis_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  // The three screens at the frame and phone sizes.
  final shots = <String, (Size, Widget)>{
    'dashboard': (
      const Size(1440, 1024),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: DashboardPage(repository: MockDashboardRepository()),
      ),
    ),
    'analysis': (
      const Size(1440, 1024),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: AnalysisPage(repository: MockAnalysisRepository()),
      ),
    ),
    'race': (
      const Size(1440, 1024),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: RacePage(),
      ),
    ),
    'dashboard_phone': (
      const Size(390, 844),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: DashboardPage(repository: MockDashboardRepository()),
      ),
    ),
    'analysis_phone': (
      const Size(390, 844),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: AnalysisPage(repository: MockAnalysisRepository()),
      ),
    ),
    'race_phone': (
      const Size(390, 844),
      const Directionality(
        textDirection: TextDirection.rtl,
        child: RacePage(),
      ),
    ),
  };

  for (final entry in shots.entries) {
    testWidgets('shot ${entry.key}', (tester) async {
      tester.view.physicalSize = entry.value.$1;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(theme: SlovacTheme.light, home: entry.value.$2),
      );
      // Wait for the mock repository data to arrive and the fonts to finish
      // loading, so the shot comes out with its full content and real fonts.
      await tester.pump(const Duration(milliseconds: 600));
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('shots/${entry.key}.png'),
      );
    });
  }
}
