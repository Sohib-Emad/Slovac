// خريطة مسار تعلم Slovac: من الصفر إلى ICPC بمشاهد حية.
//
// أول الشاشة اختيار البداية حسب مستوى الطالب، ثم المراحل الأربع
// مرتبة ودروس كل مرحلة بأهدافها وحالة إكمالها من قاعدة البيانات.
// المتقدم يقدر يتخطى لموضوع أو يدخل يحل مباشرة أو يراجع بسرعة.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../data/repositories/supabase_learning_repository.dart';
import '../../domain/entities/learning_lesson.dart';
import '../../domain/repositories/learning_repository.dart';

/// شاشة خريطة المسار المتدرج من الأساسيات إلى ICPC.
class LearningPathPage extends StatefulWidget {
  const LearningPathPage({super.key, this.repository});

  /// مصدر الدروس والتقدم؛ يُحقن في التيستات فقط.
  final LearningRepository? repository;

  @override
  State<LearningPathPage> createState() => _LearningPathPageState();
}

class _LearningPathPageState extends State<LearningPathPage> {
  late final LearningRepository _repository =
      widget.repository ?? const SupabaseLearningRepository();
  List<LearningLesson> _lessons = const [];
  Set<String> _completed = const {};
  bool _loading = true;
  bool _failed = false;
  // وضع المراجعة السريعة: الدرس يعرض ملخص المشهد والسؤال فقط.
  bool _reviewMode = false;
  // لغة البرمجة المختارة: تظهر بها أمثلة كل الدروس، وتُحفظ في البروفايل.
  ProgrammingLanguage _language = ProgrammingLanguage.cpp;
  String? _languageError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final lessons = await _repository.getLessons();
      final completed = await _repository.getCompletedSlugs();
      final language = await _repository.getPreferredLanguage();
      if (!mounted) return;
      setState(() {
        _lessons = lessons;
        _completed = completed;
        _language = language;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  // أول درس لم يُكمل بعد، وهو خطوة الطالب التالية في المسار.
  LearningLesson? get _nextLesson {
    for (final lesson in _lessons) {
      if (!_completed.contains(lesson.slug)) return lesson;
    }
    return null;
  }

  void _openLesson(LearningLesson lesson) {
    final review = _reviewMode ? '&review=1' : '';
    context.go(
      '${AppRoutes.lesson}?slug=${lesson.slug}&lang=${_language.dbValue}$review',
    );
  }

  // تغيير اللغة يحدّث الشاشة فورًا ويحفظ الاختيار في البروفايل.
  Future<void> _changeLanguage(ProgrammingLanguage language) async {
    setState(() {
      _language = language;
      _languageError = null;
    });
    try {
      await _repository.setPreferredLanguage(language);
    } catch (_) {
      if (mounted) {
        setState(() => _languageError =
            'اخترت ${language.label} على الشاشة، لكن حفظها في حسابك فشل — تأكد من تسجيل الدخول');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      activeRoute: AppRoutes.learning,
      title: 'أنت هنا: مسار تعلمك من الصفر إلى ICPC',
      subtitle:
          'مشاهد بصرية متدرجة: أساسيات البرمجة، ثم هياكل البيانات، '
          'ثم الخوارزميات، ثم مسائل ICPC. اختر من أين تبدأ.',
      child: _loading
          ? const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            )
          : _failed
              ? BentoCard(
                  child: Column(
                    children: [
                      const Text('تعذر تحميل دروس المسار من قاعدة البيانات'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _load,
                        child: const Text('حاول تاني'),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _LanguageChoice(
                      language: _language,
                      error: _languageError,
                      onChanged: _changeLanguage,
                    ),
                    const SizedBox(height: 20),
                    _StartChoices(
                      nextLesson: _nextLesson,
                      reviewMode: _reviewMode,
                      onBeginner: () {
                        final first = _lessons.firstOrNull;
                        if (first != null) _openLesson(first);
                      },
                      onAdvancedSolve: () =>
                          context.go(AppRoutes.problems),
                      onReviewChanged: (value) =>
                          setState(() => _reviewMode = value),
                    ),
                    const SizedBox(height: 20),
                    for (final stage in learningStages) ...[
                      _StageSection(
                        stage: stage,
                        lessons: [
                          for (final lesson in _lessons)
                            if (lesson.stage == stage.$1) lesson,
                        ],
                        completed: _completed,
                        nextSlug: _nextLesson?.slug,
                        onOpen: _openLesson,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
    );
  }
}

/// اختيارات البداية الثلاثة حسب مستوى الطالب.
class _StartChoices extends StatelessWidget {
  const _StartChoices({
    required this.nextLesson,
    required this.reviewMode,
    required this.onBeginner,
    required this.onAdvancedSolve,
    required this.onReviewChanged,
  });

  final LearningLesson? nextLesson;
  final bool reviewMode;
  final VoidCallback onBeginner;
  final VoidCallback onAdvancedSolve;
  final ValueChanged<bool> onReviewChanged;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'من أين تبدأ؟',
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            nextLesson == null
                ? 'أكملت كل دروس المسار — راجع بسرعة أو حل مسائل ICPC مباشرة.'
                : 'درسُك التالي: ${nextLesson!.title} — ${nextLesson!.goal}',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton(
                onPressed: onBeginner,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.lime,
                  foregroundColor: AppColors.ink,
                ),
                child: const Text('أنا مبتدئ: ابدأ من الأساسيات'),
              ),
              OutlinedButton(
                onPressed: null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white38),
                ),
                child: const Text('أعرف الأساسيات: اختر موضوعًا من الخريطة تحت'),
              ),
              OutlinedButton(
                onPressed: onAdvancedSolve,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                child: const Text('أنا متقدم: حل مباشرة'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Switch(value: reviewMode, onChanged: onReviewChanged),
              const SizedBox(width: 8),
              Text(
                'وضع المراجعة السريعة: ملخص المشهد والسؤال فقط',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// مرحلة واحدة من المسار: عنوانها ونسبة إتمامها ودروسها مرتبة.
class _StageSection extends StatelessWidget {
  const _StageSection({
    required this.stage,
    required this.lessons,
    required this.completed,
    required this.nextSlug,
    required this.onOpen,
  });

  final (String, String, String) stage;
  final List<LearningLesson> lessons;
  final Set<String> completed;
  final String? nextSlug;
  final ValueChanged<LearningLesson> onOpen;

  // وحدات المرحلة بترتيب ظهور دروسها، لتقسيم الأساسيات وحدات مرتبة.
  List<String> _unitsOf(List<LearningLesson> lessons) {
    final units = <String>[];
    for (final lesson in lessons) {
      if (!units.contains(lesson.unit)) units.add(lesson.unit);
    }
    return units;
  }

  @override
  Widget build(BuildContext context) {
    final done = lessons.where((l) => completed.contains(l.slug)).length;
    final percent =
        lessons.isEmpty ? 0 : (done * 100 / lessons.length).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage.$2,
                    style: GoogleFonts.cairo(
                      color: context.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    stage.$3,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: context.subText,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            // نسبة إتمام المرحلة من تقدم المستخدم الحقيقي.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '$done/${lessons.length} · $percent%',
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: lessons.isEmpty ? 0 : done / lessons.length,
          minHeight: 8,
          borderRadius: BorderRadius.circular(99),
          color: AppColors.lime,
          backgroundColor: context.surfaceAlt,
        ),
        const SizedBox(height: 14),
        for (final unit in _unitsOf(lessons)) ...[
          if (stage.$1 == 'basics') ...[
            Text(
              unit,
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
          ],
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final lesson in lessons.where((l) => l.unit == unit))
                SizedBox(
                  width: 320,
                  child: _LessonCard(
                    lesson: lesson,
                    done: completed.contains(lesson.slug),
                    isNext: lesson.slug == nextSlug,
                    onTap: () => onOpen(lesson),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

/// بطاقة درس: عنوانه وهدفه وحالته، والدرس التالي مميز بالليموني.
class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.done,
    required this.isNext,
    required this.onTap,
  });

  final LearningLesson lesson;
  final bool done;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      color: isNext ? AppColors.lime : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lesson.title,
                  style: GoogleFonts.cairo(
                    color: isNext ? AppColors.ink : context.text,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (done)
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.lavenderDeep),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            lesson.goal,
            style: GoogleFonts.ibmPlexSansArabic(
              color: isNext ? AppColors.ink : context.subText,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
            ),
            child: Text(done
                ? 'راجع الدرس'
                : (isNext ? 'ابدأ درسك التالي' : 'افتح الدرس')),
          ),
        ],
      ),
    );
  }
}

/// اختيار لغة البرمجة في أول المسار: بناءً عليها تظهر أمثلة الكود
/// وملاحظات الصياغة في كل درس، ويُحفظ الاختيار في البروفايل.
class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice({
    required this.language,
    required this.error,
    required this.onChanged,
  });

  final ProgrammingLanguage language;
  final String? error;
  final ValueChanged<ProgrammingLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'اختر لغة البرمجة أولًا',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'كل دروس المسار وأمثلة الكود ومساحة الكود ستظهر بلغتك '
            'المختارة، وتقدر تغيّرها في أي وقت. اختيارك الحالي: '
            '\u2066${language.label}\u2069',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 15,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final option in ProgrammingLanguage.values)
                FilledButton(
                  onPressed: () => onChanged(option),
                  style: FilledButton.styleFrom(
                    backgroundColor: option == language
                        ? AppColors.lime
                        : context.surfaceAlt,
                    foregroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 16),
                  ),
                  child: Text(
                    option.label,
                    textDirection: TextDirection.ltr,
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              error!,
              style: GoogleFonts.ibmPlexSansArabic(
                color: AppColors.danger,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
