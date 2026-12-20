// Slovac AI assistant: a floating button on internal screens that
// opens a chat panel. Replies come first from AI Horde's free
// anonymous text API, then Pollinations as a second free provider;
// neither needs a secret key in the client and both allow browser
// calls. Only an abstract learning context is sent (language,
// progress counts, next lesson title), never personal data. Message
// intent is routed explicitly: greetings and general chat get a
// conversational reply, and only a plan request generates a plan.
// When every provider is slow or down, an intent-aware local reply
// answers instead, so the chat never dead-ends or repeats a plan.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../../core/supabase/supabase_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../learning/data/repositories/supabase_learning_repository.dart';
import '../../learning/domain/entities/learning_lesson.dart';

/// Abstract learning context shared with the assistant.
class AssistantContext {
  const AssistantContext({
    required this.language,
    required this.completedLessons,
    required this.totalLessons,
    required this.nextLessonTitle,
  });

  /// Preferred programming language label.
  final String language;

  /// Lessons the student already completed.
  final int completedLessons;

  /// Total lessons in the path.
  final int totalLessons;

  /// Next unfinished lesson title, or empty when all are done.
  final String nextLessonTitle;

  /// One-line abstract summary; contains no personal data.
  String get summary => 'Language: $language. Progress: $completedLessons of '
      '$totalLessons lessons done. Next lesson: '
      '${nextLessonTitle.isEmpty ? 'path complete' : nextLessonTitle}.';
}

/// What the student is asking for, used to route the reply and to
/// decide whether the save-plan action may appear.
enum AssistantIntent { greeting, plan, explanation, general }

/// Where a reply actually came from, shown under the chat bubble so
/// the student can see whether the AI answered or local mode did.
enum AssistantSource { aiHorde, pollinations, local }

/// One assistant reply with its intent and provenance.
class AssistantReply {
  const AssistantReply({
    required this.text,
    required this.intent,
    required this.source,
  });

  /// Reply text shown to the student.
  final String text;

  /// Routed intent of the student's message.
  final AssistantIntent intent;

  /// Provider that produced this reply.
  final AssistantSource source;

  /// True only for a generated daily plan that may be saved.
  bool get isPlan => intent == AssistantIntent.plan;

  /// Short Arabic provenance label shown under the bubble.
  String get sourceLabel => switch (source) {
        AssistantSource.aiHorde => 'رد ذكاء اصطناعي',
        AssistantSource.pollinations => 'رد ذكاء اصطناعي',
        AssistantSource.local => 'رد محلي — خدمة الذكاء مش متاحة دلوقتي',
      };
}

/// One prior chat turn sent back as short conversation history.
class AssistantTurn {
  const AssistantTurn({required this.fromStudent, required this.text});

  /// True for the student's turns, false for the assistant's.
  final bool fromStudent;

  /// Turn text, already length-capped by the panel.
  final String text;
}

/// Chat backend contract, replaceable in tests.
abstract interface class AssistantService {
  /// Loads the student's abstract learning context.
  Future<AssistantContext> loadContext();

  /// Sends one message with short history and returns the reply.
  Future<AssistantReply> reply(
    String message,
    AssistantContext context, {
    List<AssistantTurn> history = const [],
  });

  /// Saves an agreed daily plan into the training tasks.
  Future<bool> saveDailyPlan(String planText, int minutesPerDay);
}

/// Real assistant: AI Horde first, Pollinations second, and an
/// intent-aware local reply as the last resort. Training tasks in
/// Supabase store the agreed plan.
class SlovacAssistantService implements AssistantService {
  SlovacAssistantService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// Hard cap on one student message, mirrored in the text field.
  static const maxMessageLength = 1000;

  /// Preferred free AI Horde models, best Arabic chat first. The
  /// list is only a preference: Horde routes to whichever of these
  /// community workers is online, and the local reply covers the
  /// case where none of them is.
  static const _hordeModels = [
    'koboldcpp/gemma-4-E4B-it',
    'koboldcpp/gemma-4-12B-it',
    'koboldcpp/Apertus-v1.5-8B',
  ];

  @override
  Future<AssistantContext> loadContext() async {
    try {
      const repository = SupabaseLearningRepository();
      final lessons = await repository.getLessons();
      final completed = await repository.getCompletedSlugs();
      final language = await repository.getPreferredLanguage();
      final next = lessons.where((l) => !completed.contains(l.slug));
      return AssistantContext(
        language: switch (language) {
          ProgrammingLanguage.cpp => 'C++',
          ProgrammingLanguage.java => 'Java',
          ProgrammingLanguage.python => 'Python',
        },
        completedLessons: completed.length,
        totalLessons: lessons.length,
        nextLessonTitle: next.isEmpty ? '' : next.first.title,
      );
    } catch (_) {
      return const AssistantContext(
        language: 'C++',
        completedLessons: 0,
        totalLessons: 26,
        nextLessonTitle: '',
      );
    }
  }

  @override
  Future<AssistantReply> reply(
    String message,
    AssistantContext context, {
    List<AssistantTurn> history = const [],
  }) async {
    final capped = message.trim().length > maxMessageLength
        ? message.trim().substring(0, maxMessageLength)
        : message.trim();
    final intent = intentOf(capped);
    // Provider order: AI Horde answered greetings, explanations,
    // and plans live from a browser-shaped request; Pollinations
    // is kept as a second chance because its anonymous tier is
    // rate-limited and its model alias was returning errors.
    final horde = await _hordeReply(capped, context, history);
    if (horde != null && _fitsIntent(horde, intent)) {
      return AssistantReply(
        text: horde,
        intent: intent,
        source: AssistantSource.aiHorde,
      );
    }
    final pollinations = await _pollinationsReply(capped, context, history);
    if (pollinations != null && _fitsIntent(pollinations, intent)) {
      return AssistantReply(
        text: pollinations,
        intent: intent,
        source: AssistantSource.pollinations,
      );
    }
    return AssistantReply(
      text: localReply(capped, context),
      intent: intent,
      source: AssistantSource.local,
    );
  }

  /// System prompt shared by both providers. It pins the dialect,
  /// the intent rules, and the abstract-only context.
  static String _systemPrompt(AssistantContext context) =>
      'أنت مساعد Slovac الودود في منصة تعلم ICPC. '
      'رد بالعامية المصرية الطبيعية فقط، وبصيغة مذكر محايدة، وباختصار. '
      'جاوب على آخر رسالة فقط ولا تكرر كلامك السابق. '
      'لو الرسالة تحية أو دردشة، رد بتحية قصيرة واسأل الطالب يحب يتعلم إيه، '
      'من غير شرح درس ومن غير خطة ومن غير ترجمة كلامه. '
      'لو طلب شرح فكرة، اشرحها في 120 كلمة بالكتير وبمثال صغير. '
      'لو طلب خطة أو سأل يذاكر قد إيه، اعمل خطة يومية مجموع دقائقها '
      'يساوي وقته المتاح بالضبط، متقسمة درس وتدريب عملي ومسألة واحدة، '
      'واكتب دقائق كل جزء. '
      'سياق تعليمي مجرد: اللغة ${context.language}، '
      'مخلص ${context.completedLessons} من ${context.totalLessons} درس، '
      'الدرس الجاي ${context.nextLessonTitle.isEmpty ? 'مراجعة' : context.nextLessonTitle}. '
      'لا تذكر السياق إلا لو مفيد فعلًا.';

  /// AI Horde anonymous generation: submit, then poll the status
  /// endpoint until done. The anonymous key is the public all-zero
  /// key Horde documents for keyless use, not a secret.
  Future<String?> _hordeReply(
    String message,
    AssistantContext context,
    List<AssistantTurn> history,
  ) async {
    const headers = {
      'Content-Type': 'application/json',
      'apikey': '0000000000',
      'Client-Agent': 'Slovac:1.0:unknown',
    };
    try {
      final prompt = StringBuffer(
        '<|im_start|>system\n${_systemPrompt(context)}<|im_end|>\n',
      );
      // Only the last two exchanges travel as history, so an old
      // reply cannot poison the current answer.
      for (final turn in history.length > 4
          ? history.sublist(history.length - 4)
          : history) {
        prompt.write(
          '<|im_start|>${turn.fromStudent ? 'user' : 'assistant'}\n'
          '${turn.text}<|im_end|>\n',
        );
      }
      prompt.write('<|im_start|>user\n$message<|im_end|>\n'
          '<|im_start|>assistant\n');
      final submitted = await _client
          .post(
            Uri.parse('https://aihorde.net/api/v2/generate/text/async'),
            headers: headers,
            body: jsonEncode({
              'prompt': prompt.toString(),
              'params': {
                'max_length': 280,
                'max_context_length': 4096,
                'temperature': 0.55,
                'top_p': 0.9,
                'rep_pen': 1.1,
                'stop_sequence': ['<|im_end|>', '<|im_start|>'],
              },
              'models': _hordeModels,
              'trusted_workers': false,
              'slow_workers': true,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (submitted.statusCode != 200 && submitted.statusCode != 202) {
        return null;
      }
      final id = (_decodeJson(submitted))['id'];
      if (id is! String || id.isEmpty) return null;
      final deadline = DateTime.now().add(const Duration(seconds: 60));
      while (DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        final status = await _client
            .get(
              Uri.parse(
                'https://aihorde.net/api/v2/generate/text/status/$id',
              ),
              headers: headers,
            )
            .timeout(const Duration(seconds: 15));
        if (status.statusCode != 200) continue;
        final body = _decodeJson(status);
        if (body['faulted'] == true) return null;
        if (body['done'] == true) {
          final generations = body['generations'] as List?;
          if (generations == null || generations.isEmpty) return null;
          final text = (generations.first as Map)['text'];
          if (text is String) return _cleanReply(text);
          return null;
        }
      }
    } catch (_) {
      // Fall through to the next provider.
    }
    return null;
  }

  /// Pollinations OpenAI-compatible endpoint as the second free
  /// provider. Its anonymous tier allows about one reply per
  /// network per 45 seconds, so failures here are expected and
  /// simply fall through to the local reply.
  Future<String?> _pollinationsReply(
    String message,
    AssistantContext context,
    List<AssistantTurn> history,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('https://text.pollinations.ai/openai/chat/completions'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': 'openai-fast',
              'messages': [
                {'role': 'system', 'content': _systemPrompt(context)},
                for (final turn in history.length > 4
                    ? history.sublist(history.length - 4)
                    : history)
                  {
                    'role': turn.fromStudent ? 'user' : 'assistant',
                    'content': turn.text,
                  },
                {'role': 'user', 'content': message},
              ],
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      final body = _decodeJson(response);
      final choices = body['choices'] as List?;
      if (choices == null || choices.isEmpty || choices.first is! Map) {
        return null;
      }
      final replyMessage = (choices.first as Map)['message'];
      if (replyMessage is! Map) return null;
      final content = replyMessage['content'];
      return content is String ? _cleanReply(content) : null;
    } catch (_) {
      return null;
    }
  }

  /// Decodes a JSON response body as UTF-8 explicitly, because
  /// Arabic replies must survive regardless of charset headers.
  static Map _decodeJson(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes)) as Map;
    } on FormatException {
      return jsonDecode(response.body) as Map;
    }
  }

  /// Strips reasoning tags and HTML breaks some community models
  /// emit, and caps the reply so one answer cannot flood the panel.
  static String? _cleanReply(String raw) {
    var text = raw
        .replaceAll(RegExp(r'<think>.*?</think>', dotAll: true), '')
        .replaceAll('<br>', '\n')
        .trim();
    if (text.length > 4000) text = text.substring(0, 4000).trim();
    return text.isEmpty ? null : text;
  }

  /// Normalizes Arabic spelling variants so intent keywords match
  /// however the student typed them.
  static String _normalize(String message) => message
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064B-\u0652]'), '')
      .replaceAll(RegExp('[إأآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'[؟?!.,،؛:]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Routes one student message to its intent. A plan is produced
  /// only for an explicit plan or daily-amount request, or a bare
  /// bare available-time answer in minutes or hours.
  static AssistantIntent intentOf(String message) {
    final text = _normalize(message);
    final bareTime = RegExp(
      r'^(30|45|60|90|120)? ?(دقيقه|دقائق|ساعه|ساعتين|ساعات)$',
    ).hasMatch(text);
    if (bareTime ||
        text.contains('خطه') ||
        text.contains('plan') ||
        text.contains('جدول') ||
        text.contains('اذاكر قد ايه') ||
        text.contains('اذاكر قد اي') ||
        text.contains('ادرس قد ايه') ||
        text.contains('كل يوم')) {
      return AssistantIntent.plan;
    }
    const greetings = [
      'ازيك',
      'عامل ايه',
      'عامل اي',
      'اخبارك',
      'السلام عليكم',
      'اهلا',
      'هلا',
      'هاي',
      'صباح الخير',
      'مساء الخير',
      'hello',
      'hi',
    ];
    if (greetings.any((g) => text == g || text.startsWith('$g '))) {
      return AssistantIntent.greeting;
    }
    if (text.contains('اشرح') ||
        text.contains('يعني ايه') ||
        text.contains('فكره') ||
        text.contains('ازاي') ||
        text.contains('ليه')) {
      return AssistantIntent.explanation;
    }
    return AssistantIntent.general;
  }

  /// Guards against a provider ignoring the intent rules: a
  /// greeting reply carrying a plan, or a plan reply with no
  /// minutes, is rejected so the next source can answer properly.
  static bool _fitsIntent(String reply, AssistantIntent intent) {
    final text = _normalize(reply);
    return switch (intent) {
      AssistantIntent.greeting =>
        reply.length <= 320 && !text.contains('خطه') && !text.contains('دقيقه'),
      AssistantIntent.plan => text.contains('دقيقه') || text.contains('دقائق'),
      AssistantIntent.explanation || AssistantIntent.general => true,
    };
  }

  /// Intent-aware local fallback, used only when both AI providers
  /// fail. A greeting gets a greeting back; only a plan request
  /// gets the generated daily plan.
  static String localReply(String message, AssistantContext context) {
    return switch (intentOf(message)) {
      AssistantIntent.greeting =>
        'أهلًا بيك، أنا تمام الحمد لله. إنت عامل إيه؟ '
            'تحب نشرح فكرة، ولا نعمل خطة مذاكرة لليوم؟',
      AssistantIntent.plan => localPlan(message, context),
      AssistantIntent.explanation => 'تمام، خلينا نشرحها ببساطة. '
          '${context.nextLessonTitle.isEmpty ? 'قولّي اسم الفكرة اللي واقفة معاك' : 'الدرس الجاي عندك «${context.nextLessonTitle}»، افتحه وهتلاقي المشهد الحي بيشرح الفكرة خطوة خطوة، وبعده تدريب عملي صغير'}. '
          'ولو قصدك فكرة تانية اكتب اسمها وأنا أبسّطها لك.',
      AssistantIntent.general => 'تمام، أنا معاك. قولّي قصدك بالظبط، أو اختار: '
          'أشرح لك فكرة، ولا أعملك خطة مذاكرة لليوم؟',
    };
  }

  /// Local daily plan from the student's own progress, split
  /// across lesson, practice, and one problem.
  static String localPlan(String message, AssistantContext context) {
    final minutes = _minutesFrom(message) ?? 60;
    final lessonMinutes = (minutes * 0.4).round();
    final practiceMinutes = (minutes * 0.35).round();
    final problemMinutes = minutes - lessonMinutes - practiceMinutes;
    final next = context.nextLessonTitle.isEmpty
        ? 'مراجعة سريعة لأضعف موضوع عندك'
        : 'درس «${context.nextLessonTitle}»';
    return 'تمام، دي خطة يومية على قد $minutes دقيقة بلغة '
        '${context.language}، وإنت مخلص ${context.completedLessons} '
        'من ${context.totalLessons} درس:\n'
        '• $lessonMinutes دقيقة: $next بالمشهد الحي والشرح.\n'
        '• $practiceMinutes دقيقة: تدريب الدرس العملي وسؤاله.\n'
        '• $problemMinutes دقيقة: مسألة واحدة من المسائل وجرّبها '
        'بـ Run قبل Submit.\n'
        'لو الوقت ده مش مناسب قولّي تقدر تذاكر قد إيه كل يوم '
        'وأنا أظبط الخطة، ولو عاوز أحفظها في مهام التدريب دوس '
        '«احفظ الخطة».';
  }

  /// Extracts a minutes-per-day number from the student's message,
  /// including bare one-hour and two-hour answers.
  static int? _minutesFrom(String message) {
    final text = _normalize(message);
    if (text == 'ساعتين') return 120;
    if (text == 'ساعه') return 60;
    final match = RegExp(r'(\d{1,3})').firstMatch(text);
    if (match == null) return null;
    final value = int.parse(match.group(1)!);
    if (text.contains('ساع')) return value * 60;
    return value >= 10 && value <= 600 ? value : null;
  }

  @override
  Future<bool> saveDailyPlan(String planText, int minutesPerDay) async {
    if (!SupabaseConfig.isSignedIn) return false;
    try {
      final client = SupabaseConfig.client;
      final userId = SupabaseConfig.currentUser!.id;
      var plan = await client
          .from('training_plans')
          .select('id')
          .eq('user_id', userId)
          .eq('status', 'active')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      plan ??= await client
          .from('training_plans')
          .insert({
            'user_id': userId,
            'title': 'خطة Slovac اليومية',
            'focus_topics': ['مسار التعلم'],
            'weekly_goal': (minutesPerDay * 7 / 60).round(),
            'status': 'active',
            'week_number': 1,
          })
          .select('id')
          .single();
      await client.from('training_tasks').insert({
        'plan_id': plan['id'],
        'user_id': userId,
        'day_label': 'اليوم',
        'title': 'خطة المساعد: $minutesPerDay دقيقة مذاكرة',
        'topic': 'مسار التعلم',
        'status': 'today',
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Floating assistant button shown on internal screens.
class AssistantFab extends StatelessWidget {
  const AssistantFab({super.key, this.service});

  /// Injectable service for tests; null uses the real assistant.
  final AssistantService? service;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      key: const ValueKey('assistant-fab'),
      backgroundColor: AppColors.ink,
      foregroundColor: AppColors.lime,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _AssistantPanel(service: service),
      ),
      icon: const Icon(Icons.smart_toy_rounded),
      label: Text(
        'المساعد',
        style: GoogleFonts.cairo(fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// One chat message in the assistant panel.
class _ChatMessage {
  const _ChatMessage(this.text, {required this.fromStudent, this.sourceLabel});

  final String text;
  final bool fromStudent;

  /// Provenance label for assistant replies; null for the student
  /// and for the opening greeting.
  final String? sourceLabel;
}

/// Chat panel with quick actions and a daily-plan flow.
class _AssistantPanel extends StatefulWidget {
  const _AssistantPanel({this.service});

  final AssistantService? service;

  @override
  State<_AssistantPanel> createState() => _AssistantPanelState();
}

class _AssistantPanelState extends State<_AssistantPanel> {
  late final AssistantService _service;
  final _controller = TextEditingController();
  final _messages = <_ChatMessage>[
    const _ChatMessage(
      'أهلًا بيك في Slovac. أنا مساعدك: أقدر أعملك خطة مذاكرة '
      'يومية على قد وقتك ومستواك، أو أشرحلك فكرة. '
      'تقدر تذاكر قد إيه كل يوم؟',
      fromStudent: false,
    ),
  ];
  AssistantContext? _context;
  bool _busy = false;
  String? _lastPlan;
  int _minutesPerDay = 60;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SlovacAssistantService();
    _service.loadContext().then((context) {
      if (mounted) setState(() => _context = context);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Sends one message with short history and appends the reply.
  /// The save-plan action is armed only by an actual plan reply,
  /// never by a greeting or an explanation.
  Future<void> _send(String raw) async {
    var message = raw.trim();
    if (message.isEmpty || _busy) return;
    if (message.length > SlovacAssistantService.maxMessageLength) {
      message = message.substring(0, SlovacAssistantService.maxMessageLength);
    }
    final minutes = SlovacAssistantService._minutesFrom(message);
    if (minutes != null) _minutesPerDay = minutes;
    final history = [
      for (final turn in _messages.skip(1))
        AssistantTurn(fromStudent: turn.fromStudent, text: turn.text),
    ];
    setState(() {
      _busy = true;
      _messages.add(_ChatMessage(message, fromStudent: true));
      _controller.clear();
    });
    final context = _context ?? await _service.loadContext();
    _context = context;
    final reply = await _service.reply(message, context, history: history);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (reply.isPlan) _lastPlan = reply.text;
      _messages.add(
        _ChatMessage(
          reply.text,
          fromStudent: false,
          sourceLabel: reply.sourceLabel,
        ),
      );
    });
  }

  /// Saves the last plan into the student's training tasks.
  Future<void> _savePlan() async {
    if (_lastPlan == null || _busy) return;
    setState(() => _busy = true);
    final saved = await _service.saveDailyPlan(_lastPlan!, _minutesPerDay);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _messages.add(
        _ChatMessage(
          saved
              ? 'اتحفظت الخطة في مهام التدريب. افتح شاشة التدريب '
                  'وهتلاقيها مهمة اليوم.'
              : 'مقدرتش أحفظ الخطة دلوقتي، تأكد إنك مسجل دخولك '
                  'وحاول تاني.',
          fromStudent: false,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.78;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        height: height,
        margin: const EdgeInsets.all(14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: AppColors.lime,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.smart_toy_rounded, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  'مساعد Slovac',
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final action in [
                  'اعمل لي خطة اليوم',
                  'أذاكر قد إيه؟',
                  'اشرح لي فكرة',
                  '30 دقيقة',
                  'ساعة',
                  'ساعتين',
                ])
                  ActionChip(
                    label: Text(action, style: GoogleFonts.ibmPlexSansArabic()),
                    onPressed: _busy ? null : () => _send(action),
                  ),
                if (_lastPlan != null)
                  ActionChip(
                    label: Text('احفظ الخطة',
                        style: GoogleFonts.ibmPlexSansArabic()),
                    avatar: const Icon(Icons.bookmark_added_rounded, size: 16),
                    onPressed: _busy ? null : _savePlan,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return Align(
                    alignment: message.fromStudent
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      constraints: const BoxConstraints(maxWidth: 520),
                      decoration: BoxDecoration(
                        color: message.fromStudent
                            ? AppColors.lavender
                            : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            message.text,
                            style: GoogleFonts.ibmPlexSansArabic(height: 1.6),
                          ),
                          if (message.sourceLabel != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              message.sourceLabel!,
                              style: GoogleFonts.ibmPlexSansArabic(
                                fontSize: 11,
                                color: AppColors.ink2,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: LinearProgressIndicator(color: AppColors.lime),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: _send,
                    maxLength: SlovacAssistantService.maxMessageLength,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'اكتب سؤالك أو وقتك المتاح...',
                      hintStyle: GoogleFonts.ibmPlexSansArabic(),
                      filled: true,
                      fillColor: AppColors.surfaceAlt,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _busy ? null : () => _send(_controller.text),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.lime,
                  ),
                  child: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
