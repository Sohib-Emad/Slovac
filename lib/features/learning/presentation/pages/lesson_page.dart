// شاشة درس واحد من مسار التعلم: مشهد متحرك ثم كود ثم سؤال.
//
// الطالب يتنقل بين إطارات المشهد أو يشغله، يرى مثال الكود، يجاوب
// سؤالًا تفاعليًا فوريًا، وعند الإكمال يُحفظ تقدمه في قاعدة
// البيانات. وضع المراجعة السريعة يعرض ملخص المشهد والسؤال فقط.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../problem_statement/presentation/widgets/visual_scene_view.dart';
import '../../data/repositories/supabase_learning_repository.dart';
import '../../domain/entities/learning_lesson.dart';
import '../../domain/repositories/learning_repository.dart';

/// شاشة درس قابل للعب من مسار التعلم.
class LessonPage extends StatefulWidget {
  const LessonPage({
    super.key,
    required this.slug,
    this.review = false,
    this.language,
    this.repository,
  });

  /// معرّف الدرس المطلوب.
  final String slug;

  /// لغة البرمجة المطلوبة من رابط الدرس، وإلا لغة البروفايل.
  final ProgrammingLanguage? language;

  /// وضع المراجعة السريعة للمتقدمين.
  final bool review;

  /// مصدر الدروس والتقدم؛ يُحقن في التيستات فقط.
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
  // لغة عرض الكود والصياغة في هذا الدرس، قابلة للتغيير والحفظ.
  ProgrammingLanguage _language = ProgrammingLanguage.cpp;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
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
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  // تشغيل المشهد: الإطارات تتقدم تلقائيًا وتعيد من الأول.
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

  // تغيير لغة الدرس يبدّل الكود والصياغة فورًا ويحفظ في البروفايل.
  Future<void> _changeLanguage(ProgrammingLanguage language) async {
    setState(() => _language = language);
    try {
      await _repository.setPreferredLanguage(language);
    } catch (_) {
      // العرض تبدّل على الشاشة؛ فشل الحفظ لا يوقف الدرس.
    }
  }

  // اختيار إجابة السؤال يحفظ إكمال الدرس فورًا في قاعدة البيانات.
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
                    onPressed: _frame == 0
                        ? null
                        : () => setState(() => _frame--),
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
                        child: Text(option.label, textDirection: TextDirection.ltr),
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
                onPressed: () =>
                    context.go(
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

/// الشرح العربي الوافي للدرس: الفكرة ولماذا، وتتبع المثال خطوة
/// خطوة، والأخطاء الشائعة، وتمرين التطبيق.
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
