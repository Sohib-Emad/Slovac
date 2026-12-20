// Slovac AI assistant: a floating button on internal screens that
// opens a chat panel. Replies come from the free Pollinations text
// API, which needs no key in the client and allows browser calls;
// only an abstract learning context is sent (language, progress
// counts, next lesson title), never personal data. When the service
// is slow or down, a local plan generator built from the student's
// own progress answers instead, so the chat never dead-ends.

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

/// Chat backend contract, replaceable in tests.
abstract interface class AssistantService {
  /// Loads the student's abstract learning context.
  Future<AssistantContext> loadContext();

  /// Sends one message and returns the assistant reply.
  Future<String> reply(String message, AssistantContext context);

  /// Saves an agreed daily plan into the training tasks.
  Future<bool> saveDailyPlan(String planText, int minutesPerDay);
}

/// Real assistant: Pollinations for chat, local generator as backup,
/// and training tasks in Supabase for saving the agreed plan.
class SlovacAssistantService implements AssistantService {
  SlovacAssistantService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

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
  Future<String> reply(String message, AssistantContext context) async {
    try {
      final response = await _client
          .post(
            Uri.parse('https://text.pollinations.ai/openai'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'model': 'openai',
              'messages': [
                {
                  'role': 'system',
                  'content': 'You are the Slovac study assistant for an '
                      'ICPC learning platform. Reply in simple Egyptian '
                      'Arabic, short and practical. Student context: '
                      '${context.summary} When asked for a study plan, '
                      'ask how many minutes per day they can study if '
                      'unknown, then give a concrete daily plan split '
                      'into lesson, practice, and one problem.',
                },
                {'role': 'user', 'content': message},
              ],
            }),
          )
          .timeout(const Duration(seconds: 45));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body) as Map;
        final choices = body['choices'] as List?;
        Object? content;
        if (choices != null && choices.isNotEmpty && choices.first is Map) {
          final message = (choices.first as Map)['message'];
          if (message is Map) content = message['content'];
        }
        if (content is String && content.trim().isNotEmpty) {
          return content.trim();
        }
      }
    } catch (_) {
      // Fall through to the local generator below.
    }
    return localReply(message, context);
  }

  /// Local fallback: a concrete plan from the student's own progress,
  /// used whenever the external service does not answer.
  static String localReply(String message, AssistantContext context) {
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

  /// Extracts a minutes-per-day number from the student's message.
  static int? _minutesFrom(String message) {
    final match = RegExp(r'(\d{1,3})').firstMatch(message);
    if (match == null) return null;
    final value = int.parse(match.group(1)!);
    if (message.contains('ساع')) return value * 60;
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
  const _ChatMessage(this.text, {required this.fromStudent});

  final String text;
  final bool fromStudent;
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

  /// Sends one message and appends the assistant reply.
  Future<void> _send(String raw) async {
    final message = raw.trim();
    if (message.isEmpty || _busy) return;
    final minutes = SlovacAssistantService._minutesFrom(message);
    if (minutes != null) _minutesPerDay = minutes;
    setState(() {
      _busy = true;
      _messages.add(_ChatMessage(message, fromStudent: true));
      _controller.clear();
    });
    final context = _context ?? await _service.loadContext();
    _context = context;
    final reply = await _service.reply(message, context);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _lastPlan = reply;
      _messages.add(_ChatMessage(reply, fromStudent: false));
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
                      child: Text(
                        message.text,
                        style: GoogleFonts.ibmPlexSansArabic(height: 1.6),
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
                    decoration: InputDecoration(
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
