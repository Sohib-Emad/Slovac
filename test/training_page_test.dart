// اختبار واجهة شاشة التدريب: العناوين والجلسات والإحصاءات كما في Figma.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/training/presentation/pages/training_page.dart';

void main() {
  testWidgets('shows week plan, simulation and stats from the Figma frame',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: SlovacTheme.light, home: const TrainingPage()),
    );
    await tester.pumpAndSettle();
    expect(find.text('خطة التدريب'), findsOneWidget);
    expect(find.text('خطة الأسبوع'), findsOneWidget);
    expect(find.text('أسبوع 4'), findsOneWidget);
    expect(find.text('سباق شبح — 5 مسائل'), findsOneWidget);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('محاكاة مسابقة'), findsOneWidget);
    expect(find.text('02:00:00'), findsOneWidget);
    expect(find.text('ابدأ المحاكاة'), findsOneWidget);
    expect(find.text('التزامك بالخطة'), findsOneWidget);
    expect(find.text('82%'), findsOneWidget);
    expect(find.text('تركيز الأسبوع'), findsOneWidget);
  });
}
