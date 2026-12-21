// Widget test for the ghost race screen: the default state of the Figma
// frame '06 Race - Miron Amgad', then starting and finishing a real race
// and showing the report, then resetting to the frame state, with no overflow.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/race/presentation/pages/race_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final size in [const Size(390, 844), const Size(1440, 1024)]) {
    testWidgets('سباق الشبح يعرض حالة الفريم عند عرض ${size.width}px',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: RacePage(),
          ),
        ),
      );
      await tester.pump();

      // The frame title and its description (the title also appears in the
      // sidebar on wide screens, so we accept more than one match).
      expect(find.text('أنت هنا: سباق الشبح'), findsWidgets);
      expect(
        find.text(
          'ليه السباق؟ ضغط وقت آمن ضد شبح بمستواك، من غير خصم حقيقي — اختر السرعة وابدأ',
        ),
        findsOneWidget,
      );
      // The black card: the huge timer and the two race bars. Before
      // the start the pill says ready, never LIVE.
      expect(find.text('الوقت المتبقي'), findsOneWidget);
      expect(find.text('02:00:00'), findsOneWidget);
      expect(find.text('جاهز'), findsWidgets);
      expect(find.text('LIVE'), findsNothing);
      // No new-race button before the race finishes.
      expect(find.text('سباق جديد'), findsNothing);
      expect(find.text('أنت'), findsOneWidget);
      // Before any race: the player and the ghost are at the first problem.
      expect(find.text('الشبح'), findsOneWidget);
      expect(find.text('1 / 5'), findsNWidgets(2));
      expect(find.text('المسألة الحالية: DP — 1730C'), findsOneWidget);
      expect(find.text('إنهاء السباق'), findsOneWidget);
      // The report and problems cards with the frame badges.
      expect(find.text('تقرير السباق'), findsOneWidget);
      expect(
        find.text('لسه مفيش سباق خلص — ابدأ أول سباق شبح'),
        findsOneWidget,
      );
      expect(find.text('التقرير الكامل'), findsOneWidget);
      expect(find.text('مسائل السباق'), findsOneWidget);
      expect(find.text('1730C'), findsOneWidget);
      expect(find.text('1791F'), findsOneWidget);
      expect(find.text('اتحلت'), findsNothing);
      expect(find.text('جارية'), findsOneWidget);
      expect(find.text('التالي'), findsNWidgets(4));
      // The difficulty choice and start button are available before the start.
      expect(find.text('متوسط'), findsOneWidget);
      // The start button also appears in the sidebar card on wide screens.
      expect(find.text('ابدأ السباق'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Wait for Google Fonts to finish loading, then draw a final frame;
      // otherwise the test fails with the error
      // 'animation still running after dispose'.
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
    });
  }

  testWidgets('بدء السباق ثم إنهاؤه يعرض التقرير، وسباق جديد يعيد الفريم',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: RacePage(),
        ),
      ),
    );
    await tester.pump();

    // Starting the race: a three-second countdown, then the start.
    // The last 'Start race' button is the control-pills button beside the
    // title, and the first is the sidebar card button.
    await tester.tap(find.text('ابدأ السباق').last);
    await tester.pump();
    // During the countdown the start button becomes 'Get ready...'.
    expect(find.text('استعد…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    // After the start, the timer counts down from the race duration (two hours).
    expect(find.text('السباق جارٍ'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);

    // Finishing the race shows a report built from the result and stops the timer.
    await tester.tap(find.text('إنهاء السباق'));
    await tester.pump();
    expect(find.text('انتهى'), findsOneWidget);
    expect(find.textContaining('حللت'), findsOneWidget);
    expect(find.text('سباق جديد'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 'New race' restores the ready state with zeros and clears the report.
    await tester.tap(find.text('سباق جديد'));
    await tester.pump();
    expect(find.text('02:00:00'), findsOneWidget);
    expect(
      find.text('لسه مفيش سباق خلص — ابدأ أول سباق شبح'),
      findsOneWidget,
    );
    expect(find.textContaining('حللت'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
  });
}
