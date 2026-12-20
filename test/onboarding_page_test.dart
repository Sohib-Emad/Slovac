// Widget test for the onboarding screen: steps, level, handle, and first plan, as in Figma.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/features/onboarding/presentation/pages/onboarding_page.dart';

void main() {
  testWidgets('shows setup steps, levels and first plan from the Figma frame',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: SlovacTheme.light, home: const OnboardingPage()),
    );
    await tester.pumpAndSettle();
    // Wait for Google Fonts to finish loading, then draw a final frame;
    // otherwise the system-fonts-changed message arrives after the screen
    // is closed and the test fails with 'animation still running after dispose'.
    await tester.runAsync(() => GoogleFonts.pendingFonts());
    await tester.pump();
    expect(find.text('إعداد حسابك'), findsOneWidget);
    expect(find.text('١ مستواك'), findsOneWidget);
    expect(find.text('الهاندل على Codeforces'), findsOneWidget);
    expect(find.text('مستواك الحالي؟'), findsOneWidget);
    expect(find.text('متوسط'), findsOneWidget);
    expect(find.text('بحل مسائل 1200-1600'), findsOneWidget);
    expect(find.text('أول خطة لك'), findsOneWidget);
    expect(find.text('ابدأ الخطة'), findsOneWidget);
  });
}
