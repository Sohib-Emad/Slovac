// Widget test for the training dashboard screen: the cards from the
// Figma frame '04 Dashboard - Miron Amgad' at the frame size and on a phone, with no overflow.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:slovac/features/dashboard/data/repositories/mock_dashboard_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final size in [const Size(390, 844), const Size(1440, 1024)]) {
    testWidgets('لوحة التدريب تعرض كروت الفريم عند عرض ${size.width}px',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: DashboardPage(repository: MockDashboardRepository()),
          ),
        ),
      );
      // Wait for the mock repository data to arrive, then draw a final frame.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      // Wait for Google Fonts to finish loading, then draw a final frame;
      // otherwise the system-fonts-changed message arrives after the screen
      // is closed and the test fails with 'animation still running after dispose'.
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();

      // The frame title and its description.
      expect(find.text('أنت هنا: لوحة تدريبك'), findsOneWidget);
      expect(
        find.text('خطوتك التالية في الأعلى، وأرقامك تحتها بمعنى كل رقم'),
        findsOneWidget,
      );
      // The long white card: the huge number, the circles, and the two progress bars.
      expect(find.text('مسائل حللتها وقُبلت'), findsOneWidget);
      expect(find.text('128'), findsOneWidget);
      expect(find.text('+12%'), findsOneWidget);
      expect(find.text('64'), findsOneWidget);
      expect(find.text('41'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      // The two small cards and the black card.
      expect(find.text('أسرع حل مقبول'), findsOneWidget);
      expect(find.text('0.42s'), findsOneWidget);
      expect(find.text('دقة تسليماتك'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('تحليل الأداء'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('7h 15m'), findsOneWidget);
      // The next-session banner and the simulation button.
      expect(find.text('خطوتك التالية الآن'), findsOneWidget);
      expect(find.text('اليوم 7 مساءً'), findsOneWidget);
      expect(find.text('افتح مسألة اليوم'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
