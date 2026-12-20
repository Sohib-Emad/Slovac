// Widget test for the training screen: headings, sessions, and stats, as in Figma.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/training/presentation/pages/training_page.dart';
import 'package:slovac/features/training/data/repositories/mock_training_repository.dart';

void main() {
  testWidgets('shows week plan, simulation and stats from the Figma frame',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: const TrainingPage(repository: MockTrainingRepository()),
      ),
    );
    await tester.pumpAndSettle();
    // Wait for Google Fonts to finish loading, then draw a final frame;
    // otherwise the system-fonts-changed message arrives after the screen
    // is closed and the test fails with 'animation still running after dispose'.
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(find.text('أنت هنا: خطة تدريبك'), findsOneWidget);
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
