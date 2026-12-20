// Tests for the Slovac AI assistant: the floating button opens the
// chat panel, a quick action produces a daily plan, and the local
// fallback generator splits the available minutes across lesson,
// practice, and one problem.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/assistant/presentation/assistant_fab.dart';

/// Fake assistant returning a fixed context and the local plan.
class _FakeAssistant implements AssistantService {
  @override
  Future<AssistantContext> loadContext() async => const AssistantContext(
        language: 'Java',
        completedLessons: 5,
        totalLessons: 26,
        nextLessonTitle: 'الشروط',
      );

  @override
  Future<String> reply(String message, AssistantContext context) async =>
      SlovacAssistantService.localReply(message, context);

  @override
  Future<bool> saveDailyPlan(String planText, int minutesPerDay) async => true;
}

void main() {
  test('local plan splits minutes and uses student progress', () {
    const context = AssistantContext(
      language: 'Java',
      completedLessons: 5,
      totalLessons: 26,
      nextLessonTitle: 'الشروط',
    );
    final plan = SlovacAssistantService.localReply('90 دقيقة', context);
    expect(plan, contains('90 دقيقة'));
    expect(plan, contains('36 دقيقة'));
    expect(plan, contains('الشروط'));
    expect(plan, contains('5'));
  });

  testWidgets('FAB opens chat and quick action makes a plan', (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: const Center(child: Text('لوحة التحكم')),
          floatingActionButton: AssistantFab(service: _FakeAssistant()),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('assistant-fab')));
    await tester.pumpAndSettle();
    expect(find.text('مساعد Slovac'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual5-assistant-chat.png'),
    );
    await tester.tap(find.text('اعمل لي خطة اليوم'));
    await tester.pumpAndSettle();
    expect(find.textContaining('خطة يومية'), findsOneWidget);
    expect(find.text('احفظ الخطة'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual5-assistant-plan.png'),
    );
    await tester.tap(find.text('احفظ الخطة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('اتحفظت الخطة'), findsOneWidget);
  });
}
