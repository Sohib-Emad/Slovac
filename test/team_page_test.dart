// اختبار واجهة شاشة الفريق: الجدول وكارت الدعوة وتنبيه الكوتش كما في Figma.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/team/presentation/pages/team_page.dart';
import 'package:slovac/features/team/data/repositories/mock_team_repository.dart';

void main() {
  testWidgets('shows roster, invite card and coach alert from the Figma frame',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const TeamPage(repository: MockTeamRepository()),
      ),
    );
    await tester.pumpAndSettle();
    // انتظار اكتمال تحميل خطوط Google Fonts ثم رسم إطار أخير؛ بدون ذلك
    // تصل رسالة تغيّر خطوط النظام بعد إغلاق الشاشة فيفشل الاختبار بخطأ
    // «animation still running after dispose».
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(find.text('أنت هنا: فريقك والكوتش'), findsOneWidget);
    expect(find.text('ادعُ طلابك'), findsOneWidget);
    expect(find.text('slovac.app/t/icpc-26'), findsOneWidget);
    expect(find.text('انسخ الرابط'), findsOneWidget);
    expect(find.text('عبد الباقي'), findsOneWidget);
    expect(find.text('حنين'), findsOneWidget);
    expect(find.text('سارة'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('خطوة الكوتش التالية'), findsOneWidget);
    expect(find.text('جدول الجلسة'), findsOneWidget);
  });
}
