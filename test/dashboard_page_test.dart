import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/placeholders/presentation/pages/placeholder_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final size in [const Size(390, 844), const Size(1440, 1024)]) {
    testWidgets('لوحة التدريب تظهر دون أخطاء عند عرض ${size.width}px',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: PlaceholderPage(title: 'Dashboard', owner: 'Miron'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('آخر المحاولات'), findsOneWidget);
      expect(find.text('تقدمك في الموضوعات'), findsOneWidget);
      expect(find.text('سباق شبح جديد'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
