// اختبار واجهة شاشة تحليل الأداء: كروت فريم Figma
// «05 Analysis — Miron Amgad» بأرقام فترة «شهر»، وتبديل الفترة
// إلى «أسبوع» يغيّر الأرقام فعليًّا، دون فيض على الهاتف والفريم.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/analysis/presentation/pages/analysis_page.dart';
import 'package:slovac/features/analysis/data/repositories/mock_analysis_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  for (final size in [const Size(390, 844), const Size(1440, 1024)]) {
    testWidgets('تحليل الأداء يعرض تقرير الفريم عند عرض ${size.width}px',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: SlovacTheme.light,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: AnalysisPage(repository: MockAnalysisRepository()),
          ),
        ),
      );
      // انتظار وصول تقرير المستودع التجريبي ثم رسم إطار أخير.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      // عنوان الفريم ووصفه بعدد محاولات فترة «شهر».
      expect(find.text('أنت هنا: تحليل أدائك'), findsOneWidget);
      expect(
        find.text(
          'من آخر 42 محاولة: قوي في إيه، ضعيف في إيه، وخطوتك التالية في الأسفل',
        ),
        findsOneWidget,
      );
      // الكروت الأربعة الصغيرة بأرقام الفريم.
      expect(find.text('أقوى موضوع'), findsOneWidget);
      expect(find.text('متوسط الوقت'), findsOneWidget);
      expect(find.text('24m'), findsOneWidget);
      expect(find.text('متوسط المحاولات'), findsOneWidget);
      expect(find.text('1.8'), findsOneWidget);
      expect(find.text('نسبة القبول'), findsOneWidget);
      expect(find.text('68%'), findsOneWidget);
      // كارتا النشاط والقوة وبانر الخلاصة.
      expect(find.text('نشاط آخر 8 أسابيع'), findsOneWidget);
      expect(find.text('سلسلة 12 يوم'), findsOneWidget);
      expect(find.text('قوتك حسب الموضوع'), findsOneWidget);
      expect(find.text('86%'), findsWidgets);
      expect(find.text('خطوتك التالية من التحليل'), findsOneWidget);
      expect(find.text('افتح خطة تدريبك'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // تبديل الفترة إلى «أسبوع» يعيد تحميل التقرير بأرقام مختلفة.
      await tester.tap(find.text('أسبوع'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(
        find.text(
          'من آخر 14 محاولة: قوي في إيه، ضعيف في إيه، وخطوتك التالية في الأسفل',
        ),
        findsOneWidget,
      );
      expect(find.text('64%'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // انتظار اكتمال تحميل خطوط Google Fonts ثم رسم إطار أخير؛
      // بدون ذلك يفشل الاختبار بخطأ
      // «animation still running after dispose».
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();
    });
  }
}
