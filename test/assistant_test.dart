// Tests for the Slovac AI assistant: intent routing (greetings
// never get a plan), provider order and provenance, the local
// fallback, and the floating button chat panel.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:slovac/features/assistant/presentation/assistant_fab.dart';

/// Fake assistant answering by intent like the real service.
class _FakeAssistant implements AssistantService {
  @override
  Future<AssistantContext> loadContext() async => const AssistantContext(
        language: 'Java',
        completedLessons: 5,
        totalLessons: 26,
        nextLessonTitle: 'الشروط',
      );

  @override
  Future<AssistantReply> reply(
    String message,
    AssistantContext context, {
    List<AssistantTurn> history = const [],
  }) async {
    final intent = SlovacAssistantService.intentOf(message);
    return AssistantReply(
      text: switch (intent) {
        AssistantIntent.greeting =>
          'أهلًا بيك! أنا تمام الحمد لله، تحب نتعلم إيه دلوقتي؟',
        AssistantIntent.plan =>
          SlovacAssistantService.localPlan(message, context),
        AssistantIntent.explanation =>
          'الفكرة ببساطة: قسّم المشكلة لأجزاء صغيرة وخزّن حلولها.',
        AssistantIntent.general => 'تمام، أنا معاك. تحب نشرح فكرة؟',
      },
      intent: intent,
      source: AssistantSource.aiHorde,
    );
  }

  @override
  Future<bool> saveDailyPlan(String planText, int minutesPerDay) async => true;
}

/// JSON response with explicit UTF-8 bytes, like a real server.
http.Response _jsonResponse(Object body, int status) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );

const _context = AssistantContext(
  language: 'Python',
  completedLessons: 2,
  totalLessons: 26,
  nextLessonTitle: 'البرمجة الديناميكية DP',
);

void main() {
  test('intent routing: greetings chat, only plan requests plan', () {
    expect(SlovacAssistantService.intentOf('ازيك'), AssistantIntent.greeting);
    expect(
        SlovacAssistantService.intentOf('عامل اي'), AssistantIntent.greeting);
    expect(
        SlovacAssistantService.intentOf('عامل إيه؟'), AssistantIntent.greeting);
    expect(SlovacAssistantService.intentOf('اعمل لي خطة اليوم'),
        AssistantIntent.plan);
    expect(
        SlovacAssistantService.intentOf('أذاكر قد إيه؟'), AssistantIntent.plan);
    expect(SlovacAssistantService.intentOf('30 دقيقة'), AssistantIntent.plan);
    expect(SlovacAssistantService.intentOf('ساعة'), AssistantIntent.plan);
    expect(
      SlovacAssistantService.intentOf('اشرح لي فكرة البرمجة الديناميكية'),
      AssistantIntent.explanation,
    );
  });

  test('local fallback answers the message, never repeats a plan', () {
    final greeting = SlovacAssistantService.localReply('ازيك', _context);
    expect(greeting, contains('أهلًا'));
    expect(greeting, isNot(contains('خطة يومية')));
    final again = SlovacAssistantService.localReply('عامل اي', _context);
    expect(again, isNot(contains('دقيقة:')));
    final plan = SlovacAssistantService.localReply('90 دقيقة', _context);
    expect(plan, contains('90 دقيقة'));
    expect(plan, contains('36 دقيقة'));
  });

  test('AI Horde reply carries AI provenance and abstract context only',
      () async {
    String? sentPrompt;
    final service = SlovacAssistantService(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/async')) {
          sentPrompt = (jsonDecode(request.body) as Map)['prompt'] as String;
          return _jsonResponse({'id': 'job-1'}, 202);
        }
        return _jsonResponse({
          'done': true,
          'generations': [
            {'text': 'أهلًا بيك! تحب نتعلم إيه؟'}
          ],
        }, 200);
      }),
    );
    final reply = await service.reply('ازيك', _context);
    expect(reply.source, AssistantSource.aiHorde);
    expect(reply.intent, AssistantIntent.greeting);
    expect(reply.text, contains('أهلًا'));
    expect(sentPrompt, contains('Python'));
    expect(sentPrompt, isNot(contains('@')));
  });

  test('a plan-shaped greeting reply is rejected for the next provider',
      () async {
    final service = SlovacAssistantService(
      client: MockClient((request) async {
        if (request.url.host == 'aihorde.net') {
          if (request.url.path.endsWith('/async')) {
            return _jsonResponse({'id': 'job-2'}, 202);
          }
          return _jsonResponse({
            'done': true,
            'generations': [
              {'text': 'دي خطة يومية: 60 دقيقة مذاكرة'}
            ],
          }, 200);
        }
        return _jsonResponse({
          'choices': [
            {
              'message': {'content': 'تمام الحمد لله، تحب نتعلم إيه؟'}
            }
          ],
        }, 200);
      }),
    );
    final reply = await service.reply('عامل اي', _context);
    expect(reply.source, AssistantSource.pollinations);
    expect(reply.text, contains('تمام'));
    expect(reply.isPlan, isFalse);
  });

  test('both providers down falls back to an intent-aware local reply',
      () async {
    final service = SlovacAssistantService(
      client: MockClient((_) async => http.Response('down', 502)),
    );
    final reply = await service.reply('ازيك', _context);
    expect(reply.source, AssistantSource.local);
    expect(reply.text, contains('أهلًا'));
    expect(reply.text, isNot(contains('خطة يومية')));
  });

  testWidgets('FAB chat: greeting first, save-plan only after a plan',
      (tester) async {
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

    // A greeting gets a greeting back, with AI provenance and no
    // save-plan action.
    await tester.enterText(find.byType(TextField), 'ازيك');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('أهلًا بيك!'), findsOneWidget);
    expect(find.text('رد ذكاء اصطناعي'), findsOneWidget);
    expect(find.text('احفظ الخطة'), findsNothing);

    await tester.enterText(find.byType(TextField), 'عامل اي');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('احفظ الخطة'), findsNothing);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual6-assistant-conversation.png'),
    );

    // Only the plan request arms the save action.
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
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.textContaining('اتحفظت الخطة'), findsOneWidget);
  });
}
