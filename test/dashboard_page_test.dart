// اختبار واجهة شاشة لوحة التدريب: كروت فريم Figma
// «04 Dashboard — Miron Amgad» على مقاس الفريم وعلى الهاتف دون فيض.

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
      // انتظار وصول بيانات المستودع التجريبي ثم رسم إطار أخير.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      // انتظار اكتمال تحميل خطوط Google Fonts ثم رسم إطار أخير؛ بدون
      // ذلك تصل رسالة تغيّر خطوط النظام بعد إغلاق الشاشة فيفشل
      // الاختبار بخطأ «animation still running after dispose».
      await tester.runAsync(() => GoogleFonts.pendingFonts());
      await tester.pump();

      // عنوان الفريم ووصفه.
      expect(find.text('أنت هنا: لوحة تدريبك'), findsOneWidget);
      expect(
        find.text('خطوتك التالية في الأعلى، وأرقامك تحتها بمعنى كل رقم'),
        findsOneWidget,
      );
      // الكارت الأبيض الطويل: الرقم الضخم والدوائر وشريطا التقدم.
      expect(find.text('مسائل حللتها وقُبلت'), findsOneWidget);
      expect(find.text('128'), findsOneWidget);
      expect(find.text('+12%'), findsOneWidget);
      expect(find.text('64'), findsOneWidget);
      expect(find.text('41'), findsOneWidget);
      expect(find.text('23'), findsOneWidget);
      // الكارتان الصغيران والكارت الأسود.
      expect(find.text('أسرع حل مقبول'), findsOneWidget);
      expect(find.text('0.42s'), findsOneWidget);
      expect(find.text('دقة تسليماتك'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('تحليل الأداء'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('7h 15m'), findsOneWidget);
      // بانر الجلسة القادمة وزر المحاكاة.
      expect(find.text('خطوتك التالية الآن'), findsOneWidget);
      expect(find.text('اليوم 7 مساءً'), findsOneWidget);
      expect(find.text('افتح مسألة اليوم'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
