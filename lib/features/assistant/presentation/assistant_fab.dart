// Slovac AI assistant: a floating button on internal screens that
// opens a chat panel with Slo, Slovac's Egyptian-dialect assistant.
// Replies come first from Kilo Gateway's free Solar Mini route,
// then other free keyless providers; none needs a secret key in
// the client and all allow browser calls. Only an abstract
// learning context is sent (language, progress counts, next lesson
// title), never personal data. A quality guard rejects repetition
// loops, leaked reasoning, and canned replies repeated from the
// conversation, then the next provider gets a chance. When every
// provider is slow or down, a varied intent-aware local reply
// answers instead, so the chat never dead-ends or repeats a plan.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../../../core/supabase/supabase_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/slovac_logo.dart';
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
enum AssistantIntent {
  greeting,
  plan,
  explanation,
  general,
  name,
  insult,
  ambiguous,
}

/// Where a reply actually came from, shown under the chat bubble so
/// the student can see whether the AI answered or local mode did.
enum AssistantSource { kilo, aiHorde, pollinations, local }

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
        AssistantSource.kilo ||
        AssistantSource.aiHorde ||
        AssistantSource.pollinations =>
          'رد ذكاء اصطناعي',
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

/// Real assistant: Kilo's free Solar Mini first because it was the
/// fastest and most natural Egyptian-dialect model in live tests,
/// then stronger AI Horde models and Pollinations, with a varied
/// intent-aware local reply as the last resort. Training tasks in
/// Supabase store the agreed plan.
class SlovacAssistantService implements AssistantService {
  SlovacAssistantService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// Hard cap on one student message, mirrored in the text field.
  static const maxMessageLength = 1000;

  /// Kilo's anonymous free route. Solar Mini answered every live
  /// test message in roughly one to three seconds with varied,
  /// natural Egyptian dialect, unlike the previous small Horde
  /// model that fell into a repetition loop.
  static const _kiloModel = 'upstage/solar-mini-4-5-free';

  /// Stronger free AI Horde fallbacks. They can be much slower
  /// than Kilo because community workers queue requests, so they
  /// are a quality backup rather than the primary route.
  static const _hordeModels = [
    'koboldcpp/gemma-4-12B-it',
    'koboldcpp/Mistral-Small-24B-Instruct-2501-IQ4_XS',
    'Qwen/Qwen4-35B-A3B',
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
    // Provider order is based on live comparison on the exact
    // messages that exposed the old model: Kilo Solar Mini was
    // fast and varied, stronger Horde models were a slower backup,
    // and Pollinations is a final free chance despite rate limits.
    // Every candidate must pass the same quality guard.
    final attempts = <(AssistantSource, Future<String?> Function())>[
      (
        AssistantSource.kilo,
        () => _kiloReply(capped, context, history, intent),
      ),
      (
        AssistantSource.aiHorde,
        () => _hordeReply(capped, context, history, intent),
      ),
      (
        AssistantSource.pollinations,
        () => _pollinationsReply(capped, context, history, intent),
      ),
    ];
    for (final (source, attempt) in attempts) {
      final text = await attempt();
      if (text != null && passesQuality(text, capped, history)) {
        return AssistantReply(text: text, intent: intent, source: source);
      }
    }
    return AssistantReply(
      text: localReply(capped, context, history: history),
      intent: intent,
      source: AssistantSource.local,
    );
  }

  /// Shared persona prompt. Slo has a fixed name and a light
  /// Egyptian personality, answers the actual message, varies its
  /// wording, and only turns a request into a plan when asked.
  static String _systemPrompt(AssistantContext context) =>
      'إنت «سلو»، مساعد Slovac الذكي لتعلم ICPC. '
      'شخصيتك مصرية خفيفة وودودة وواثقة، وبتتكلم عامية مصرية طبيعية '
      'من غير فصحى تقيلة ومن غير ما تكرر نفس الجملة. '
      'رد على آخر رسالة نفسها وبتنويع حقيقي، ومتحولش كل كلام لخطة أو درس. '
      'لو الرسالة كلمة واحدة غامضة زي «ولا»، رد بخفة واسأل يقصد إيه '
      'أو عايز نعمل إيه. لو سأل اسمك قول اسمك سلو مساعد Slovac، '
      'ولو كرر السؤال رد بصياغة مختلفة. لو شتمك أو استفزك، متزعلش '
      'ومتردش الشتيمة؛ رد بهدوء وخفة دم وارجع للمساعدة. '
      'التحية ترد تحية وتسأل عن حاله أو هدفه بصياغة مختلفة كل مرة. '
      'الشرح يكون بسيطًا وبمثال صغير في حدود 120 كلمة. '
      'الخطة بس لو طلب خطة أو وقت مذاكرة، وساعتها اكتب ثلاث نقاط فقط: '
      'درس، تدريب عملي، مسألة واحدة، واكتب دقائق كل نقطة بحيث مجموعها '
      'يساوي وقته المتاح بالضبط، من غير سطر إجمالي منفصل. '
      'متذكرش إنك نموذج لغوي ومتعرضش تفكيرك الداخلي. '
      'سياق تعليمي مجرد: اللغة ${context.language}، '
      'مخلص ${context.completedLessons} من ${context.totalLessons} درس، '
      'الدرس الجاي ${context.nextLessonTitle.isEmpty ? 'مراجعة' : context.nextLessonTitle}؛ '
      'متذكروش إلا لو مفيد فعلًا.';

  /// Recent turns shared with providers: enough context to vary
  /// wording and understand follow-ups, without letting an old
  /// bad reply dominate the conversation.
  static List<AssistantTurn> _recentHistory(List<AssistantTurn> history) =>
      history.length > 8 ? history.sublist(history.length - 8) : history;

  /// Sampling settings shared by OpenAI-compatible providers.
  /// Repetition penalties discourage loops while the temperature
  /// keeps chat wording varied; plans and explanations get more
  /// room than greetings and short follow-ups.
  static Map<String, Object> _sampling(AssistantIntent intent) => {
        'temperature': 0.72,
        'top_p': 0.92,
        'presence_penalty': 0.35,
        'frequency_penalty': 0.55,
        'max_tokens': switch (intent) {
          AssistantIntent.plan || AssistantIntent.explanation => 420,
          _ => 220,
        },
      };

  /// Kilo Gateway anonymous free route. No secret key is sent;
  /// only the abstract learning context in the system prompt and
  /// the student's own chat turns leave the browser.
  Future<String?> _kiloReply(
    String message,
    AssistantContext context,
    List<AssistantTurn> history,
    AssistantIntent intent,
  ) async {
    try {
      final response = await _client
          .post(
            Uri.parse('https://api.kilo.ai/api/gateway/chat/completions'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': _kiloModel,
              'messages': [
                {'role': 'system', 'content': _systemPrompt(context)},
                for (final turn in _recentHistory(history))
                  {
                    'role': turn.fromStudent ? 'user' : 'assistant',
                    'content': turn.text,
                  },
                {'role': 'user', 'content': message},
              ],
              ..._sampling(intent),
            }),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode != 200) return null;
      return _openAiContent(response);
    } catch (_) {
      return null;
    }
  }

  /// Extracts assistant text from an OpenAI-compatible response.
  static String? _openAiContent(http.Response response) {
    final body = _decodeJson(response);
    final choices = body['choices'] as List?;
    if (choices == null || choices.isEmpty || choices.first is! Map) {
      return null;
    }
    final replyMessage = (choices.first as Map)['message'];
    if (replyMessage is! Map) return null;
    final content = replyMessage['content'];
    return content is String ? _cleanReply(content) : null;
  }

  /// AI Horde anonymous generation: submit, then poll the status
  /// endpoint until done. The anonymous key is the public all-zero
  /// key Horde documents for keyless use, not a secret.
  Future<String?> _hordeReply(
    String message,
    AssistantContext context,
    List<AssistantTurn> history,
    AssistantIntent intent,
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
      for (final turn in _recentHistory(history)) {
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
                'max_length': switch (intent) {
                  AssistantIntent.plan || AssistantIntent.explanation => 420,
                  _ => 220,
                },
                'max_context_length': 4096,
                'temperature': 0.72,
                'top_p': 0.92,
                'rep_pen': 1.18,
                'rep_pen_range': 512,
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
      final deadline = DateTime.now().add(const Duration(seconds: 45));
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

  /// Pollinations OpenAI-compatible endpoint as the final free
  /// provider. Its anonymous tier allows about one reply per
  /// network per 45 seconds, so failures here are expected and
  /// simply fall through to the local reply.
  Future<String?> _pollinationsReply(
    String message,
    AssistantContext context,
    List<AssistantTurn> history,
    AssistantIntent intent,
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
                for (final turn in _recentHistory(history))
                  {
                    'role': turn.fromStudent ? 'user' : 'assistant',
                    'content': turn.text,
                  },
                {'role': 'user', 'content': message},
              ],
              ..._sampling(intent),
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return null;
      return _openAiContent(response);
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
        .replaceAll(RegExp(r'<\|channel\|?>thought\s*<channel\|>'), '')
        .replaceAll(RegExp(r'<\|[^>]+\|>'), '')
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
  /// available-time answer in minutes or hours. Name questions,
  /// insults, and ambiguous one-word messages get their own route
  /// so neither providers nor the local fallback answer them with
  /// a canned greeting.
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
    if (text.contains('اسمك') ||
        text.contains('مين انت') ||
        text.contains('انت مين')) {
      return AssistantIntent.name;
    }
    const insults = ['حمار', 'غبي', 'اهبل', 'عبيط', 'زفت', 'خرا'];
    if (insults.any(text.contains)) return AssistantIntent.insult;
    const ambiguous = ['ولا', 'ايه', 'ها', 'طب', 'وبعدين', 'يعني'];
    if (ambiguous.contains(text)) return AssistantIntent.ambiguous;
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

  /// Quality guard for every provider reply. It rejects leaked
  /// reasoning, repetition loops, replies that mostly repeat an
  /// earlier assistant turn, non-Arabic chat, and replies that do
  /// not fit the routed intent. A rejection is not shown to the
  /// student; the next provider, then the local reply, answers.
  static bool passesQuality(
    String reply,
    String message,
    List<AssistantTurn> history,
  ) {
    final intent = intentOf(message);
    final text = _normalize(reply);
    if (reply.trim().length < 2 || _hasRepetitionLoop(reply)) return false;
    if (_looksLikeReasoning(reply) || !_mostlyArabic(reply)) return false;
    if (_repeatsEarlierReply(reply, history)) return false;

    final carriesPlan = text.contains('خطه') ||
        text.contains('دقيقه') ||
        text.contains('دقائق') ||
        text.contains('دقايق');
    return switch (intent) {
      AssistantIntent.greeting ||
      AssistantIntent.name ||
      AssistantIntent.insult ||
      AssistantIntent.ambiguous ||
      AssistantIntent.general =>
        reply.length <= 700 && !carriesPlan && _fitsChatIntent(reply, intent),
      AssistantIntent.explanation => reply.length >= 40,
      AssistantIntent.plan => _isUsablePlan(reply, message),
    };
  }

  /// Extra checks for short conversational intents: Slo must say
  /// its name when asked, ask what an ambiguous word means, and
  /// never answer an insult with an insult.
  static bool _fitsChatIntent(String reply, AssistantIntent intent) {
    final text = _normalize(reply);
    return switch (intent) {
      AssistantIntent.name => text.contains('سلو'),
      AssistantIntent.ambiguous =>
        reply.contains('؟') || reply.contains('?') || text.contains('قصدك'),
      AssistantIntent.insult =>
        !['انت حمار', 'انت غبي', 'انت اهبل'].any(text.contains),
      _ => true,
    };
  }

  /// A usable plan names a lesson, practice, and one problem, and
  /// its minute parts add up to the requested time when the
  /// student stated one. This rejects plans that silently swap
  /// the problem for review or invent a different total.
  static bool _isUsablePlan(String reply, String message) {
    final text = _normalize(reply);
    final hasParts = (text.contains('درس') || text.contains('شرح')) &&
        (text.contains('تدريب') || text.contains('تطبيق')) &&
        (text.contains('مساله') || text.contains('مسأله'));
    if (!hasParts) return false;
    final parts = RegExp(r'(\d{1,3})\s*(?:دقيقه|دقائق|دقايق)')
        .allMatches(text)
        .map((match) => int.parse(match.group(1)!))
        .toList();
    if (parts.length < 3) return false;
    final requested = _minutesFrom(message);
    if (requested == null) return true;
    // Providers sometimes state the total as well as the parts;
    // accept either the parts alone or total-plus-parts.
    final sum = parts.fold<int>(0, (total, part) => total + part);
    return sum == requested || sum == requested * 2;
  }

  /// Detects the failure seen live: one word or phrase repeated
  /// dozens of times. Ordinary plans and explanations repeat a
  /// few domain words, so thresholds stay well above that.
  static bool _hasRepetitionLoop(String reply) {
    final words =
        _normalize(reply).split(' ').where((word) => word.length > 1).toList();
    if (words.length < 12) return false;
    final counts = <String, int>{};
    for (final word in words) {
      counts[word] = (counts[word] ?? 0) + 1;
    }
    final mostRepeated = counts.values.reduce((a, b) => a > b ? a : b);
    if (mostRepeated >= 8 && mostRepeated / words.length > 0.25) {
      return true;
    }
    if (counts.length / words.length < 0.42) return true;
    final trigrams = <String, int>{};
    for (var i = 0; i + 2 < words.length; i++) {
      final trigram = words.sublist(i, i + 3).join(' ');
      trigrams[trigram] = (trigrams[trigram] ?? 0) + 1;
      if (trigrams[trigram]! >= 4) return true;
    }
    return false;
  }

  /// Some routed free models leak English chain-of-thought into
  /// the content field; that is never a student-facing reply.
  static bool _looksLikeReasoning(String reply) {
    final text = reply.toLowerCase();
    const markers = [
      "here's a thinking process",
      'the user is asking',
      'the user said',
      'we need to follow instructions',
      'analyze user input',
      'according to the instructions',
      'let me craft',
      'draft response',
    ];
    return markers.any(text.contains);
  }

  /// Chat replies must actually be Arabic, while allowing Latin
  /// terms such as DP, Python, Run, and Submit inside them.
  static bool _mostlyArabic(String reply) {
    final arabic = RegExp(r'[\u0600-\u06FF]').allMatches(reply).length;
    final latin = RegExp(r'[A-Za-z]').allMatches(reply).length;
    return arabic >= 8 && arabic / (arabic + latin) > 0.55;
  }

  /// Rejects a reply that is the same canned sentence as an
  /// earlier assistant turn, using word-set similarity so small
  /// punctuation or word-order changes cannot slip through.
  static bool _repeatsEarlierReply(
    String reply,
    List<AssistantTurn> history,
  ) {
    final words = _normalize(reply).split(' ').toSet();
    for (final turn in history.where((turn) => !turn.fromStudent)) {
      final earlier = _normalize(turn.text).split(' ').toSet();
      if (words.isEmpty || earlier.isEmpty) continue;
      final shared = words.intersection(earlier).length;
      final union = words.union(earlier).length;
      if (shared / union > 0.72) return true;
    }
    return false;
  }

  /// Varied intent-aware local fallback, used only when every AI
  /// provider fails or is rejected. Wording rotates with the
  /// conversation length so repeated questions do not receive the
  /// identical sentence, and only a plan request gets a plan.
  static String localReply(
    String message,
    AssistantContext context, {
    List<AssistantTurn> history = const [],
  }) {
    final variant = history.where((turn) => !turn.fromStudent).length % 3;
    return switch (intentOf(message)) {
      AssistantIntent.greeting => const [
          'أهلًا بيك، أنا تمام الحمد لله. إنت عامل إيه؟ '
              'تحب نشرح فكرة ولا نرتب مذاكرة النهاردة؟',
          'تمام يا بطل، جاهز أسمعك. أخبارك إيه، ووقف معاك إيه؟',
          'بخير الحمد لله. قولّي، نبدأ منين النهاردة؟',
        ][variant],
      AssistantIntent.name => const [
          'اسمي سلو، مساعد Slovac اللي هيمشي معاك في المسار خطوة خطوة.',
          'أنا سلو يا صاحبي، مساعدك هنا في Slovac. نكمل منين؟',
          'سلو، ده اسمي وخلاص 😄 مساعد Slovac لتعلم ICPC.',
        ][variant],
      AssistantIntent.insult => const [
          'ههه ماشي، أنا سلو مش حمار 😄 لو في حاجة معصباك قولّي '
              'وأنا أساعدك نفكها.',
          'تمام، خدت الرسالة بروح رياضية. إيه اللي واقف معاك وأنا أظبطه؟',
          'ولا يهمك، خلينا نرجع للمفيد. عايز نشرح إيه دلوقتي؟',
        ][variant],
      AssistantIntent.ambiguous => const [
          'ولا إيه بالضبط؟ 😄 قصدك حاجة معينة ولا عايز نبدأ منين؟',
          'كلمة واحدة كده محتاجة ترجمة منك. عايز تسأل عن إيه؟',
          'تمام، بس وضّحلي قصدك شوية وأنا معاك على طول.',
        ][variant],
      AssistantIntent.plan => localPlan(message, context),
      AssistantIntent.explanation => 'تمام، خلينا نشرحها ببساطة. '
          '${context.nextLessonTitle.isEmpty ? 'قولّي اسم الفكرة اللي واقفة معاك' : 'الدرس الجاي عندك «${context.nextLessonTitle}»، افتحه وهتلاقي المشهد الحي بيشرح الفكرة خطوة خطوة، وبعده تدريب عملي صغير'}. '
          'ولو قصدك فكرة تانية اكتب اسمها وأنا أبسّطها لك.',
      AssistantIntent.general => const [
          'تمام، أنا معاك. قولّي قصدك بالظبط، أو اختار: '
              'أشرح لك فكرة، ولا أعملك خطة مذاكرة لليوم؟',
          'فاهمك، بس زوّدني تفصيلة صغيرة عشان أجاوبك صح.',
          'ماشي، خلينا نمسكها واحدة واحدة. إيه أول حاجة واقفة معاك؟',
        ][variant],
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

/// Floating assistant button shown on internal screens: a fully
/// round black button carrying the Slovac logo inside its lime
/// rounded square, with a small "Slovac AI" badge directly above
/// it. The compact footprint keeps page content visible on both
/// mobile and desktop, in light and dark themes.
class AssistantFab extends StatelessWidget {
  const AssistantFab({super.key, this.service});

  /// Injectable service for tests; null uses the real assistant.
  final AssistantService? service;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          key: const ValueKey('assistant-fab-badge'),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.lime, width: 1.2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              'Slovac AI',
              style: GoogleFonts.cairo(
                color: AppColors.lime,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Semantics(
          button: true,
          label: 'Slovac AI — سلو مساعد Slovac',
          child: Tooltip(
            message: 'Slovac AI',
            child: SizedBox(
              width: 64,
              height: 64,
              child: FloatingActionButton(
                key: const ValueKey('assistant-fab'),
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.lime,
                elevation: 6,
                shape: const CircleBorder(
                  side: BorderSide(color: Colors.white, width: 2),
                ),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => _AssistantPanel(service: service),
                ),
                child: Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const SlovacLogo(size: 28),
                ),
              ),
            ),
          ),
        ),
      ],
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
      'أهلًا بيك في Slovac، أنا سلو مساعدك. أقدر أشرحلك فكرة '
      'أو أعملك خطة مذاكرة على قد وقتك. تحب نبدأ بإيه؟',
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
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const SlovacLogo(size: 26),
                ),
                const SizedBox(width: 10),
                Text(
                  'سلو — مساعد Slovac',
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
                    label: Text(
                      'احفظ الخطة',
                      style: GoogleFonts.ibmPlexSansArabic(),
                    ),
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
