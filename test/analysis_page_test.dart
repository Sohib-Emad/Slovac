import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/analysis/presentation/pages/analysis_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('تحليل الأداء يعرض التقرير ويتجاوب على الهاتف', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const AnalysisPage(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('تحليل الأداء'), findsOneWidget);
    expect(find.text('قوي في'), findsOneWidget);
    expect(find.text('محتاج شغل'), findsOneWidget);
    expect(find.text('آخر المحاولات'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('أسبوع'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('12'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
