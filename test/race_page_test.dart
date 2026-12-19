// اختبار واجهة شاشة سباق الشبح: حالة فريم Figma
// «06 Race — Miron Amgad» الافتراضية، ثم بدء سباق فعلي وإنهاؤه
// وعرض التقرير، ثم إعادة الشاشة لحالة الفريم، دون فيض.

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

      // عنوان الفريم ووصفه (العنوان يظهر أيضًا في الشريط الجانبي
      // على الشاشات الواسعة، لذا نقبل أكثر من نتيجة).
      expect(find.text('أنت هنا: سباق الشبح'), findsWidgets);
      expect(
        find.text(
          'ليه السباق؟ ضغط وقت آمن ضد شبح بمستواك، من غير خصم حقيقي — اختر السرعة وابدأ',
        ),
        findsOneWidget,
      );
      // الكارت الأسود: العداد الضخم وكبسولة LIVE وشريطا السباق.
      expect(find.text('الوقت المتبقي'), findsOneWidget);
      expect(find.text('02:00:00'), findsOneWidget);
      expect(find.text('LIVE'), findsOneWidget);
      expect(find.text('أنت'), findsOneWidget);
      // قبل أي سباق: اللاعب والشبح عند المسألة الأولى.
      expect(find.text('الشبح'), findsOneWidget);
      expect(find.text('1 / 5'), findsNWidgets(2));
      expect(find.text('المسألة الحالية: DP — 1730C'), findsOneWidget);
      expect(find.text('إنهاء السباق'), findsOneWidget);
      // كارتا التقرير والمسائل بشارات الفريم.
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
      // اختيار الصعوبة وزر البدء متاحان قبل الانطلاق.
      expect(find.text('متوسط'), findsOneWidget);
      // زر البدء يظهر أيضًا في كارت الشريط الجانبي على الواسعة.
      expect(find.text('ابدأ السباق'), findsWidgets);
      expect(tester.takeException(), isNull);

      // انتظار اكتمال تحميل خطوط Google Fonts ثم رسم إطار أخير؛
      // بدون ذلك يفشل الاختبار بخطأ
      // «animation still running after dispose».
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

    // بدء السباق: عدّ تنازلي ثلاث ثوانٍ ثم انطلاق.
    // آخر زر «ابدأ السباق» هو زر كبسولات التحكم بجانب العنوان،
    // والأول زر كارت الشريط الجانبي.
    await tester.tap(find.text('ابدأ السباق').last);
    await tester.pump();
    // أثناء العد التنازلي يتحول زر البدء إلى «استعد…».
    expect(find.text('استعد…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    // بعد الانطلاق يتحرك العداد من مدة السباق (ساعتين) نزولًا.
    expect(find.text('السباق جارٍ'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('02:00:00'), findsNothing);
    expect(tester.takeException(), isNull);

    // إنهاء السباق يعرض تقريرًا مبنيًّا من النتيجة ويوقف المؤقّت.
    await tester.tap(find.text('إنهاء السباق'));
    await tester.pump();
    expect(find.text('انتهى'), findsOneWidget);
    expect(find.textContaining('حللت'), findsOneWidget);
    expect(find.text('سباق جديد'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // «سباق جديد» يعيد حالة الاستعداد بأصفار ويمسح التقرير.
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
