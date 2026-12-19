// اختبار مؤقت لتوليد سكرين شوتس شاشات ميرون الثلاث للمراجعة
// البصرية مقابل فريمات Figma، على مقاس الفريم وعلى الهاتف.
// يُشغَّل بـ --update-goldens ويُحذف قبل الدفع، فلا يُعتمد عليه
// كاختبار دائم.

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

  // الشاشات الثلاث بمقاسي الفريم والهاتف.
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
      // انتظار وصول بيانات المستودعات التجريبية واكتمال الخطوط
      // حتى تخرج اللقطة بمحتواها الكامل وخطوطها الحقيقية.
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
