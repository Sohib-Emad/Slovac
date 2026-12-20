// Tests for Slo, the Slovac AI assistant: intent routing,
// provider order and provenance, the repetition quality guard,
// varied local fallback replies, and the round logo floating
// button with its Slovac AI badge.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:http/testing.dart';
import 'package:slovac/core/theme/slovac_theme.dart';
import 'package:slovac/core/widgets/slovac_logo.dart';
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
        AssistantIntent.greeting => message.contains('عامل')
            ? 'تمام يا بطل، جاهز أسمعك. أخبارك إيه؟'
            : 'أهلًا بيك! أنا تمام الحمد لله، تحب نتعلم إيه دلوقتي؟',
        AssistantIntent.plan =>
          SlovacAssistantService.localPlan(message, context),
        AssistantIntent.explanation =>
          'الفكرة ببساطة: قسّم المشكلة لأجزاء صغيرة وخزّن حلولها.',
        AssistantIntent.name => 'اسمي سلو، مساعد Slovac. نكمل منين؟',
        AssistantIntent.insult =>
          'ههه أنا سلو مش حمار 😄 قولّي إيه اللي واقف معاك.',
        AssistantIntent.ambiguous => 'ولا إيه بالضبط؟ قصدك نبدأ منين؟',
        AssistantIntent.general => 'تمام، أنا معاك. تحب نشرح فكرة؟',
      },
      intent: intent,
      source: AssistantSource.kilo,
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
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    // Load the bundled fonts so golden screenshots show real text
    // instead of placeholder blocks.
    for (final (family, file) in [
      ('Cairo', 'Cairo-Black'),
      ('Cairo_regular', 'Cairo-Regular'),
      ('Cairo_bold', 'Cairo-Bold'),
      ('Cairo_extrabold', 'Cairo-ExtraBold'),
      ('Cairo_black', 'Cairo-Black'),
      ('IBM Plex Sans Arabic', 'IBMPlexSansArabic-Regular'),
      ('IBMPlexSansArabic_regular', 'IBMPlexSansArabic-Regular'),
      ('IBMPlexSansArabic_medium', 'IBMPlexSansArabic-Medium'),
      ('IBMPlexSansArabic_semibold', 'IBMPlexSansArabic-SemiBold'),
      ('IBMPlexSansArabic_bold', 'IBMPlexSansArabic-Bold'),
    ]) {
      final loader = FontLoader(family);
      final bytes = File('assets/google_fonts/$file.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      await loader.load();
    }
  });

  test('intent routing: chat stays chat, only plan requests plan', () {
    expect(SlovacAssistantService.intentOf('ازيك'), AssistantIntent.greeting);
    expect(
      SlovacAssistantService.intentOf('عامل اي'),
      AssistantIntent.greeting,
    );
    expect(
      SlovacAssistantService.intentOf('عامل إيه؟'),
      AssistantIntent.greeting,
    );
    expect(SlovacAssistantService.intentOf('ولا'), AssistantIntent.ambiguous);
    expect(
      SlovacAssistantService.intentOf('انت اسمك اي'),
      AssistantIntent.name,
    );
    expect(
      SlovacAssistantService.intentOf('اسمك اي يعني'),
      AssistantIntent.name,
    );
    expect(SlovacAssistantService.intentOf('انت حمار'), AssistantIntent.insult);
    expect(
      SlovacAssistantService.intentOf('اعمل لي خطة اليوم'),
      AssistantIntent.plan,
    );
    expect(
      SlovacAssistantService.intentOf('أذاكر قد إيه؟'),
      AssistantIntent.plan,
    );
    expect(SlovacAssistantService.intentOf('30 دقيقة'), AssistantIntent.plan);
    expect(SlovacAssistantService.intentOf('ساعة'), AssistantIntent.plan);
    expect(
      SlovacAssistantService.intentOf('اشرح لي فكرة البرمجة الديناميكية'),
      AssistantIntent.explanation,
    );
  });

  test('local fallback is varied and answers each message itself', () {
    final replies = [
      SlovacAssistantService.localReply('ولا', _context),
      SlovacAssistantService.localReply('انت اسمك اي', _context),
      SlovacAssistantService.localReply(
        'اسمك اي يعني',
        _context,
        history: const [
          AssistantTurn(fromStudent: false, text: 'اسمي سلو'),
        ],
      ),
      SlovacAssistantService.localReply('انت حمار', _context),
      SlovacAssistantService.localReply('ازيك', _context),
    ];
    expect(replies.toSet(), hasLength(replies.length));
    expect(replies[0], contains('قصدك'));
    expect(replies[1], contains('سلو'));
    expect(replies[2], contains('سلو'));
    expect(replies[3], contains('مش حمار'));
    expect(replies[4], contains('أهلًا'));
    for (final reply in replies) {
      expect(reply, isNot(contains('خطة يومية')));
    }
    final plan = SlovacAssistantService.localReply('90 دقيقة', _context);
    expect(plan, contains('90 دقيقة'));
    expect(plan, contains('36 دقيقة'));
  });

  test('quality guard rejects loops, reasoning, and canned repeats', () {
    final loop = 'إيه خلاص؟ ${List.filled(40, 'امتحانات').join(' ')}';
    expect(
      SlovacAssistantService.passesQuality(loop, 'ولا', const []),
      isFalse,
    );
    expect(
      SlovacAssistantService.passesQuality(
        "Here's a thinking process: the user is asking his name.",
        'انت اسمك اي',
        const [],
      ),
      isFalse,
    );
    const canned = 'أنا مساعد Slovac الودود. تحب تتعلم إيه؟';
    expect(
      SlovacAssistantService.passesQuality(canned, 'انت حمار', const [
        AssistantTurn(fromStudent: false, text: canned),
      ]),
      isFalse,
    );
    expect(
      SlovacAssistantService.passesQuality(
        'ههه أنا سلو مش حمار 😄 قولّي إيه اللي واقف معاك.',
        'انت حمار',
        const [AssistantTurn(fromStudent: false, text: canned)],
      ),
      isTrue,
    );
    expect(
      SlovacAssistantService.passesQuality(
        'خطة ساعة: 25 دقيقة درس، 20 دقيقة تدريب، 15 دقيقة مسألة.',
        'اعمل لي خطة اليوم، أقدر أذاكر ساعة',
        const [],
      ),
      isTrue,
    );
    expect(
      SlovacAssistantService.passesQuality(
        'خطة ساعة: 25 دقيقة درس، 20 دقيقة تدريب، 5 دقائق مراجعة.',
        'اعمل لي خطة اليوم، أقدر أذاكر ساعة',
        const [],
      ),
      isFalse,
    );
  });

  test('Kilo Solar Mini is primary with sampling and abstract context',
      () async {
    Map? sentBody;
    final service = SlovacAssistantService(
      client: MockClient((request) async {
        expect(request.url.host, 'api.kilo.ai');
        sentBody = jsonDecode(request.body) as Map;
        return _jsonResponse(
          {
            'model': 'upstage/solar-mini-4-5-free',
            'choices': [
              {
                'message': {'content': 'ولا إيه بالضبط؟ قصدك نبدأ منين؟'},
              }
            ],
          },
          200,
        );
      }),
    );
    final reply = await service.reply('ولا', _context);
    expect(reply.source, AssistantSource.kilo);
    expect(reply.intent, AssistantIntent.ambiguous);
    expect(sentBody?['model'], 'upstage/solar-mini-4-5-free');
    expect(sentBody?['temperature'], 0.72);
    expect(sentBody?['frequency_penalty'], 0.55);
    final messages = sentBody?['messages'] as List;
    expect(messages.first['content'], contains('سلو'));
    expect(messages.first['content'], contains('Python'));
    expect(messages.first['content'], isNot(contains('@')));
  });

  test('a repetition loop from Kilo is rejected for AI Horde', () async {
    final service = SlovacAssistantService(
      client: MockClient((request) async {
        if (request.url.host == 'api.kilo.ai') {
          return _jsonResponse(
            {
              'choices': [
                {
                  'message': {
                    'content': List.filled(40, 'امتحانات').join(' '),
                  },
                }
              ],
            },
            200,
          );
        }
        if (request.url.path.endsWith('/async')) {
          return _jsonResponse({'id': 'job-loop'}, 202);
        }
        return _jsonResponse(
          {
            'done': true,
            'generations': [
              {'text': 'ولا إيه؟ وضّحلي قصدك وأنا معاك 😄'},
            ],
          },
          200,
        );
      }),
    );
    final reply = await service.reply('ولا', _context);
    expect(reply.source, AssistantSource.aiHorde);
    expect(reply.text, contains('وضّحلي'));
  });

  test('a plan-shaped greeting reply is rejected for the next provider',
      () async {
    final service = SlovacAssistantService(
      client: MockClient((request) async {
        if (request.url.host == 'api.kilo.ai') {
          return _jsonResponse(
            {
              'choices': [
                {
                  'message': {'content': 'دي خطة يومية: 60 دقيقة مذاكرة'},
                }
              ],
            },
            200,
          );
        }
        if (request.url.path.endsWith('/async')) {
          return _jsonResponse({'id': 'job-2'}, 202);
        }
        return _jsonResponse(
          {
            'done': true,
            'generations': [
              {'text': 'تمام الحمد لله، إنت أخبارك إيه؟'},
            ],
          },
          200,
        );
      }),
    );
    final reply = await service.reply('عامل اي', _context);
    expect(reply.source, AssistantSource.aiHorde);
    expect(reply.text, contains('تمام'));
    expect(reply.isPlan, isFalse);
  });

  test('all providers down falls back to a varied local reply', () async {
    final service = SlovacAssistantService(
      client: MockClient((_) async => http.Response('down', 502)),
    );
    final reply = await service.reply('انت حمار', _context);
    expect(reply.source, AssistantSource.local);
    expect(reply.text, contains('مش حمار'));
    expect(reply.text, isNot(contains('خطة يومية')));
  });

  testWidgets('round logo FAB with Slovac AI badge opens varied chat',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1024);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.light,
        home: Scaffold(
          body: const Center(child: Text('لوحة التحكم')),
          floatingActionButton: AssistantFab(service: _FakeAssistant()),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('assistant-fab-badge')), findsOneWidget);
    expect(find.text('Slovac AI'), findsOneWidget);
    expect(find.byType(SlovacLogo), findsOneWidget);
    final fab = tester.widget<FloatingActionButton>(
      find.byKey(const ValueKey('assistant-fab')),
    );
    expect(fab.shape, isA<CircleBorder>());
    expect(
      tester.getSize(find.byKey(const ValueKey('assistant-fab'))),
      const Size(64, 64),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual7-assistant-fab.png'),
    );

    await tester.tap(find.byKey(const ValueKey('assistant-fab')));
    await tester.pumpAndSettle();
    expect(find.text('سلو — مساعد Slovac'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual5-assistant-chat.png'),
    );

    for (final message in ['ولا', 'انت اسمك اي', 'انت حمار', 'ازيك']) {
      await tester.enterText(find.byType(TextField), message);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('ولا إيه بالضبط'), findsOneWidget);
    expect(find.textContaining('اسمي سلو'), findsOneWidget);
    expect(find.textContaining('مش حمار'), findsOneWidget);
    expect(find.textContaining('أهلًا بيك! أنا تمام'), findsOneWidget);
    expect(find.text('احفظ الخطة'), findsNothing);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual7-assistant-conversation.png'),
    );

    // Only the plan request arms the save action.
    await tester.tap(find.text('اعمل لي خطة اليوم'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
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

  testWidgets('round logo FAB stays compact on mobile dark theme',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: SlovacTheme.dark,
        home: Scaffold(
          body: const Center(child: Text('لوحة التحكم')),
          floatingActionButton: AssistantFab(service: _FakeAssistant()),
        ),
      ),
    );
    expect(find.text('Slovac AI'), findsOneWidget);
    expect(find.byType(SlovacLogo), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('assistant-fab'))),
      const Size(64, 64),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/visual7-assistant-fab-mobile-dark.png'),
    );
  });
}
