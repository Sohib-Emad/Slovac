// Single-lesson screen from the learning path: an animated scene, then code, then a question.
//
// The student moves between the scene frames or plays them, sees the code example, answers
// an instant interactive question, and on completion their progress is saved in the
// database. Quick-review mode shows only the scene summary and the question.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/code_runner/code_runner.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../problem_statement/presentation/widgets/visual_scene_view.dart';
import '../../data/repositories/supabase_learning_repository.dart';
import '../../domain/entities/learning_lesson.dart';
import '../../domain/repositories/learning_repository.dart';

/// A playable lesson screen from the learning path.
class LessonPage extends StatefulWidget {
  const LessonPage({
    super.key,
    required this.slug,
    this.review = false,
    this.language,
    this.repository,
  });

  /// The requested lesson's identifier.
  final String slug;

  /// The programming language requested from the lesson link, otherwise the profile language.
  final ProgrammingLanguage? language;

  /// Quick-review mode for advanced students.
  final bool review;

  /// Source of lessons and progress; injected in tests only.
  final LearningRepository? repository;

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  late final LearningRepository _repository =
      widget.repository ?? const SupabaseLearningRepository();
  LearningLesson? _lesson;
  LearningLesson? _next;
  bool _failed = false;
  int _frame = 0;
  bool _playing = false;
  Timer? _timer;
  int? _picked;
  bool _saved = false;
  // The code and syntax display language in this lesson, changeable and saved.
  ProgrammingLanguage _language = ProgrammingLanguage.cpp;
  String? _saveError;
  // The hands-on practice editor and its state: code, running, and feedback.
  final TextEditingController _practiceController = TextEditingController();
  bool _practiceEdited = false;
  bool _practiceRunning = false;
  String? _practiceFeedback;
  bool _practiceDone = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _practiceController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final lessons = await _repository.getLessons();
      final index = lessons.indexWhere((l) => l.slug == widget.slug);
      if (!mounted) return;
      if (index < 0) {
        setState(() => _failed = true);
        return;
      }
      final language =
          widget.language ?? await _repository.getPreferredLanguage();
      if (!mounted) return;
      setState(() {
        _lesson = lessons[index];
        _next = index + 1 < lessons.length ? lessons[index + 1] : null;
        _language = language;
        _practiceController.text =
            lessons[index].practice?.starterFor(language) ??
                _freeStarter(language);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  // Scene playback: the frames advance automatically and restart from the beginning.
  void _togglePlay() {
    setState(() => _playing = !_playing);
    _timer?.cancel();
    if (_playing) {
      _timer = Timer.periodic(const Duration(milliseconds: 1600), (_) {
        if (!mounted || _lesson == null) return;
        setState(() => _frame = (_frame + 1) % _lesson!.frames.length);
      });
    }
  }

  // Changing the lesson language swaps the code and syntax immediately and saves it in the profile.
  Future<void> _changeLanguage(ProgrammingLanguage language) async {
    setState(() {
      _language = language;
      // The practice template follows the language unless the student wrote code themselves.
      if (!_practiceEdited) {
        _practiceController.text =
            _lesson?.practice?.starterFor(language) ?? _freeStarter(language);
      }
    });
    try {
      await _repository.setPreferredLanguage(language);
    } catch (_) {
      // The display already switched on screen; a save failure does not stop the lesson.
    }
  }

  // Choosing the question answer saves the lesson completion in the database immediately.
  Future<void> _pick(int option) async {
    final lesson = _lesson;
    if (lesson == null || _picked != null) return;
    setState(() => _picked = option);
    try {
      await _repository.markCompleted(
        lesson.slug,
        correct: option == lesson.question.answer,
      );
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) {
        setState(() => _saveError =
            'جاوبت، لكن حفظ التقدم فشل — تأكد من تسجيل الدخول والشبكة');
      }
    }
  }

  /// Runnable starter for a lesson with no practice record in the
  /// database, so the editor still opens with working code instead
  /// of the run button doing nothing.
  static String _freeStarter(ProgrammingLanguage language) =>
      switch (language) {
        ProgrammingLanguage.cpp =>
          '#include <bits/stdc++.h>\nusing namespace std;\n\nint main() {\n    // جرّب فكرة الدرس هنا\n    cout << "Slovac";\n    return 0;\n}',
        ProgrammingLanguage.java =>
          'public class Main {\n    public static void main(String[] args) {\n        // جرّب فكرة الدرس هنا\n        System.out.println("Slovac");\n    }\n}',
        ProgrammingLanguage.python => '# جرّب فكرة الدرس هنا\nprint("Slovac")',
      };

  // Actually runs the practice code and compares its output with the
  // expected one when the lesson has a practice record, saving
  // completion. Without a record it runs as free practice and shows
  // the real output, never pretending a comparison happened.
  Future<void> _runPractice() async {
    final lesson = _lesson;
    final practice = lesson?.practice;
    if (lesson == null || _practiceRunning) return;
    setState(() {
      _practiceRunning = true;
      _practiceFeedback = null;
    });
    try {
      final run = await defaultCodeRunner().run(
        code: _practiceController.text,
        language: _language.dbValue,
        stdin: practice?.input ?? '',
      );
      if (!mounted) return;
      if (run.isCompileError) {
        setState(() =>
            _practiceFeedback = 'الكود لم يترجم:\n${run.compileOutput.trim()}');
      } else if (run.isTimeLimit) {
        setState(() => _practiceFeedback =
            'الكود تجاوز حد الوقت. راجع الحلقات وحاول مرة أخرى.');
      } else if (!run.ranOk) {
        setState(() => _practiceFeedback =
            'الكود وقع أثناء التشغيل:\n${run.stderr.trim()}');
      } else if (practice == null) {
        // Free practice: show the real output; there is no expected
        // output to compare against and no completion is claimed.
        setState(() => _practiceFeedback =
            'اشتغل كودك فعليًا. الناتج: ${run.stdout.trim().isEmpty ? '(لا ناتج)' : run.stdout.trim()}');
      } else if (Judge0CodeRunner.normalizeOutput(run.stdout) ==
          Judge0CodeRunner.normalizeOutput(practice.expectedOutput)) {
        setState(() {
          _practiceDone = true;
          _practiceFeedback =
              'أحسنت! ناتجك صحيح: ${run.stdout.trim()} — التدريب اكتمل.';
        });
        try {
          await _repository.markPracticeCompleted(
            lesson.slug,
            code: _practiceController.text,
          );
        } catch (_) {
          if (mounted) {
            setState(() => _practiceFeedback =
                'ناتجك صحيح، لكن حفظ إتمام التدريب فشل — تأكد من تسجيل الدخول والشبكة.');
          }
        }
      } else {
        setState(() => _practiceFeedback =
            'ناتجك: ${run.stdout.trim().isEmpty ? '(لا ناتج)' : run.stdout.trim()}\nالمتوقع: ${practice.expectedOutput}\nراجع المهمة وحاول مرة أخرى.');
      }
    } on CodeRunnerException catch (e) {
      if (mounted) setState(() => _practiceFeedback = e.message);
    } catch (_) {
      if (mounted) {
        setState(
            () => _practiceFeedback = 'تعذر تشغيل الكود الآن. حاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _practiceRunning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    return AppShell(
      activeRoute: AppRoutes.learning,
      title: lesson == null
          ? 'أنت هنا: درس من مسار تعلمك'
          : 'أنت هنا: درس ${lesson.title}',
      subtitle: lesson == null
          ? 'جارٍ تحميل الدرس من قاعدة البيانات'
          : 'هدف الدرس: ${lesson.goal}',
      child: _failed
          ? BentoCard(
              child: Column(
                children: [
                  const Text('الدرس غير متاح أو تعذر تحميله'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.go(AppRoutes.learning),
                    child: const Text('ارجع لخريطة المسار'),
                  ),
                ],
              ),
            )
          : lesson == null
              ? const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                )
              : _buildLesson(context, lesson),
    );
  }

  Widget _buildLesson(BuildContext context, LearningLesson lesson) {
    final frame = lesson.frames[_frame.clamp(0, lesson.frames.length - 1)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.review)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: BentoCard(
              color: AppColors.lavender,
              child: Text(
                'مراجعة سريعة: ملخص المشهد والسؤال فقط، بلا شرح مطول.',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      frame.heading,
                      style: GoogleFonts.cairo(
                        color: context.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${_frame + 1} من ${lesson.frames.length}',
                      style: GoogleFonts.cairo(
                        color: context.subText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (frame.scene != null) VisualSceneView(scene: frame.scene!),
              const SizedBox(height: 12),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  frame.body,
                  key: ValueKey(frame.body),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 16,
                    height: 1.7,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed:
                        _frame == 0 ? null : () => setState(() => _frame--),
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'الإطار السابق',
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: _togglePlay,
                    icon: Icon(_playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded),
                    label: Text(_playing ? 'إيقاف' : 'شغّل المشهد'),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    onPressed: _frame >= lesson.frames.length - 1
                        ? null
                        : () => setState(() => _frame++),
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'الإطار التالي',
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!widget.review) ...[
          const SizedBox(height: 16),
          _ExplanationCard(lesson: lesson),
          const SizedBox(height: 16),
          BentoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'لغة هذا الدرس: \u2066${_language.label}\u2069',
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'الكود وملاحظات الصياغة تحت بلغتك المختارة. '
                  'بدّل اللغة وشوف نفس الفكرة بصياغة كل لغة.',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final option in ProgrammingLanguage.values)
                      FilledButton(
                        onPressed: () => _changeLanguage(option),
                        style: FilledButton.styleFrom(
                          backgroundColor: option == _language
                              ? AppColors.lime
                              : context.surfaceAlt,
                          foregroundColor: AppColors.ink,
                        ),
                        child: Text(option.label,
                            textDirection: TextDirection.ltr),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          BentoCard(
            color: AppColors.codeBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المشهد نفسه ككود بلغة \u2066${_language.label}\u2069',
                  style: GoogleFonts.cairo(
                    color: AppColors.lime,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                if (lesson.noteFor(_language).isNotEmpty) ...[
                  Text(
                    lesson.noteFor(_language),
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: Colors.white70,
                      fontSize: 14.5,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(
                    lesson.codeFor(_language),
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 14.5,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (!widget.review) ...[
          const SizedBox(height: 16),
          BentoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'تدريب عملي: اكتب وشغّل بنفسك',
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lesson.practice?.task ??
                      (lesson.explanation.exercise.isNotEmpty
                          ? lesson.explanation.exercise
                          : 'جرّب فكرة الدرس بكودك وشغّله فعليًا.'),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 15.5,
                    height: 1.7,
                  ),
                ),
                if (lesson.practice != null) ...[
                  const SizedBox(height: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'Input: ${lesson.practice!.input.replaceAll('\n', ' ')}   ·   Expected: ${lesson.practice!.expectedOutput.replaceAll('\n', ' ')}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextField(
                    controller: _practiceController,
                    onChanged: (_) => _practiceEdited = true,
                    maxLines: 10,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: context.bg,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _practiceRunning ? null : _runPractice,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.ink,
                  ),
                  icon: Icon(_practiceRunning
                      ? Icons.hourglass_top_rounded
                      : Icons.play_arrow_rounded),
                  label: Text(_practiceRunning
                      ? 'جارٍ تنفيذ كودك فعليًا...'
                      : lesson.practice == null
                          ? 'شغّل كودي'
                          : 'شغّل كودي وقارن الناتج'),
                ),
                if (_practiceFeedback != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _practiceFeedback!,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.text,
                      fontSize: 15,
                      fontWeight:
                          _practiceDone ? FontWeight.w800 : FontWeight.w600,
                      height: 1.7,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'جرّب بنفسك',
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                lesson.question.text,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: context.text,
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < lesson.question.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    onPressed: _picked == null ? () => _pick(i) : null,
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerRight,
                      backgroundColor: _picked == null
                          ? null
                          : (i == lesson.question.answer
                              ? AppColors.lime
                              : (i == _picked
                                  ? AppColors.danger.withValues(alpha: 0.25)
                                  : null)),
                      foregroundColor: context.text,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                    ),
                    child: Text(lesson.question.options[i]),
                  ),
                ),
              if (_picked != null) ...[
                Text(
                  _picked == lesson.question.answer
                      ? 'صح! ${lesson.question.explanation}'
                      : 'مش بالظبط. ${lesson.question.explanation}',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _saved
                      ? 'تقدمك اتحفظ في حسابك.'
                      : (_saveError ?? 'جارٍ حفظ تقدمك...'),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.subText,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (lesson.problemCode != null)
              FilledButton(
                onPressed: () => context.go(
                  '${AppRoutes.problemStatement}?code=${lesson.problemCode}',
                ),
                child: Text('طبّق على مسألة ${lesson.problemCode}'),
              ),
            if (_next != null)
              FilledButton(
                onPressed: () => context.go(
                    '${AppRoutes.lesson}?slug=${_next!.slug}&lang=${_language.dbValue}'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.ink,
                ),
                child: Text('الدرس التالي: ${_next!.title}'),
              ),
            OutlinedButton(
              onPressed: () => context.go(AppRoutes.learning),
              child: const Text('خريطة المسار'),
            ),
          ],
        ),
      ],
    );
  }
}

/// The lesson's thorough Arabic explanation: the idea and why, tracing the example step
/// by step, the common mistakes, and the application exercise.
class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({required this.lesson});

  final LearningLesson lesson;

  @override
  Widget build(BuildContext context) {
    final explanation = lesson.explanation;
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(
            text,
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        );
    Widget body(String text) => Text(
          text,
          style: GoogleFonts.ibmPlexSansArabic(
            color: context.text,
            fontSize: 15.5,
            height: 1.8,
          ),
        );
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الشرح بالتفصيل',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 21,
              fontWeight: FontWeight.w900,
            ),
          ),
          heading('ما الفكرة ولماذا تهمك؟'),
          body(explanation.idea),
          heading('تتبع المثال خطوة خطوة مع المشهد'),
          for (var i = 0; i < explanation.walkthrough.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: body('${i + 1}. ${explanation.walkthrough[i]}'),
            ),
          heading('أخطاء شائعة احذرها'),
          for (final mistake in explanation.mistakes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: body('• $mistake'),
            ),
          heading('تمرين التطبيق'),
          body(explanation.exercise),
        ],
      ),
    );
  }
}
