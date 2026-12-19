// شاشة سباق الشبح (Race)، منفَّذة على فريم Figma
// «06 Race — Miron Amgad» (1440×1024).
//
// التخطيط كما في الفريم: هيكل التطبيق المشترك، ثم كارت أسود ضخم
// بعرض المحتوى فيه «الوقت المتبقي» وعداد ضخم وكبسولة LIVE وشريطا
// تقدّم السباق (أنت بالليموني والشبح باللافندر) وسطر المسألة
// الحالية وزر «إنهاء السباق» الأبيض. وتحت الكارت: كارت ليموني
// أضيق يمينًا لتقرير السباق، وكارت أبيض أوسع شمالًا لقائمة مسائل
// السباق الخمس بشارات حالتها.
//
// الحالة الافتراضية عند فتح الشاشة هي حالة الفريم نفسها، والسباق
// قابل للعب فعليًّا: اختيار الصعوبة وزر البدء كبسولات بجانب العنوان
// عبر خاصية meta (وتنتقل أعلى المحتوى على الشاشات الضيقة)، والعداد
// والشريطان يتحركان من RaceCubit أثناء الجري، و«إنهاء السباق» ينهي
// ويعرض التقرير، وبعد الانتهاء يتحدث التقرير والقائمة من النتيجة.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/l10n/app_locale.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../domain/entities/race.dart';
import '../cubit/race_cubit.dart';

/// نقطة دخول شاشة سباق الشبح: تنشئ الـ Cubit بحالة الفريم
/// الافتراضية، وتعرض جسم الشاشة بداخله.
class RacePage extends StatelessWidget {
  const RacePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => RaceCubit(),
        child: const _RaceView(),
      );
}

/// جسم الشاشة داخل هيكل التطبيق المشترك، ويعيد البناء مع كل حالة
/// جديدة من الـ Cubit أثناء مراحل السباق الأربع.
class _RaceView extends StatelessWidget {
  const _RaceView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RaceCubit, RaceState>(
      // تنبيهات لحظات التحدي: الشبح خلص مسألة أو تقدم عليك.
      listenWhen: (previous, current) =>
          current.ghostSolved > previous.ghostSolved ||
          (current.phase == RacePhase.finished &&
              previous.phase != RacePhase.finished),
      listener: (context, state) {
        final message = state.phase == RacePhase.finished
            ? (state.report?.playerWon == true
                ? context.t(
                    'خلصت الأول وكسبت الشبح!',
                    'You finished first and beat the ghost!',
                  )
                : context.t(
                    'الشبح خلص الأول المرة دي. شوف التقرير وارجع أقوى.',
                    'The ghost finished first. Check the report and come back stronger.',
                  ))
            : context.t(
                'الشبح خلص مسألة وتقدم! نقاطه ${state.ghostPoints} مقابل ${state.playerPoints}',
                'Ghost solved a problem! ${state.ghostPoints} vs your ${state.playerPoints}',
              );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
      builder: (context, state) {
        // على الشاشات الواسعة تقف كبسولات الصعوبة وزر البدء بجانب
        // العنوان عبر meta، وعلى الضيقة تنتقل إلى أعلى المحتوى حتى
        // لا تضغط العنوان أو تفيض خارج الشاشة.
        final wide = MediaQuery.sizeOf(context).width >= 900;
        final controls = _RaceControls(state: state);

        return AppShell(
          activeRoute: AppRoutes.race,
          title: context.t('أنت هنا: سباق الشبح', 'You are here: Ghost Race'),
          subtitle: context.t(
            'ليه السباق؟ ضغط وقت آمن ضد شبح بمستواك، من غير خصم حقيقي — اختر السرعة وابدأ',
            'Why race? Safe time pressure against a ghost at your level',
          ),
          meta: wide ? controls : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!wide) ...[
                // كبسولات التحكم أعرض من شاشة الهاتف، فتُصغَّر
                // تناسبيًّا لتناسب العرض بدل أن تفيض خارجه.
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: controls,
                  ),
                ),
                const SizedBox(height: 18),
              ],
              // شرح بجملة قبل البدء: إيه اللي هيحصل وليه.
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.lavender.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  context.t(
                    'إزاي بيشتغل؟ أنت على مسألة والشبح على مسألة تانية '
                        'بيكتب لايف قدامك بسرعة مستواك. اكتب وسلّم قبله، '
                        'وفي الآخر تقرير يقولك وقعت فين بالظبط.',
                    'You solve one problem while the ghost types live on '
                        'another at your speed. Finish first; get a report.',
                  ),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 14.5,
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // الكارت الأسود الضخم بالعداد وشريطي السباق.
              _RaceBoard(state: state),
              const SizedBox(height: 20),
              // محررا المنافسة: أنت تكتب، والشبح يكتب لايف قدامك.
              _DuelEditors(state: state),
              const SizedBox(height: 20),
              // كارتا التقرير والمسائل: التقرير يمينًا وهو الأضيق،
              // والقائمة شمالًا وهي الأوسع، ويترتبان عموديًّا على
              // الشاشات الضيقة.
              LayoutBuilder(
                builder: (context, constraints) {
                  final report = _ReportCard(
                    state: state,
                    fill: constraints.maxWidth >= 900,
                  );
                  final problems = _ProblemsCard(state: state);
                  if (constraints.maxWidth < 900) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        report,
                        const SizedBox(height: 20),
                        problems,
                      ],
                    );
                  }
                  // في RTL أول عنصر هو الأيمن: التقرير أولًا بوزن
                  // أصغر، ثم قائمة المسائل الأوسع شمالًا، وارتفاعهما
                  // متساوٍ كما في الفريم.
                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 5, child: report),
                        const SizedBox(width: 20),
                        Expanded(flex: 7, child: problems),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// كبسولات التحكم في السباق: اختيار صعوبة الشبح (سهل/متوسط/سريع)
/// وزر البدء أو إعادة البدء، في كبسولة بيضاء واحدة بجانب العنوان.
class _RaceControls extends StatelessWidget {
  const _RaceControls({required this.state});

  /// حالة السباق الحالية لمعرفة الصعوبة المختارة ومرحلة السباق.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RaceCubit>();
    // الصعوبة تُختار قبل البدء أو بعد الانتهاء فقط، لا أثناء الجري.
    final canChoose =
        state.phase == RacePhase.ready || state.phase == RacePhase.finished;
    // زر البدء يعمل قبل السباق وبعد انتهائه، ويتعطل أثناء العد
    // التنازلي والجري حتى لا يبدأ سباقان فوق بعضهما.
    final canStart = canChoose;

    // تسميات مستويات الصعوبة بترتيب ظهورها من اليمين.
    final labels = <RaceDifficulty, String>{
      RaceDifficulty.easy: context.t('مبتدئ', 'Beginner'),
      RaceDifficulty.medium: context.t('متوسط', 'Intermediate'),
      RaceDifficulty.fast: context.t('متقدم', 'Advanced'),
    };

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // كبسولات الصعوبة: المختارة سوداء بنص أبيض.
          for (final entry in labels.entries)
            Material(
              color: entry.key == state.difficulty
                  ? AppColors.ink
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap:
                    canChoose ? () => cubit.chooseDifficulty(entry.key) : null,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  child: Text(
                    entry.value,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: entry.key == state.difficulty
                          ? Colors.white
                          : context.subText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 6),
          // زر البدء الليموني، وتتغير تسميته بحسب مرحلة السباق.
          FilledButton(
            onPressed: canStart ? cubit.start : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.lime,
              foregroundColor: AppColors.onLime,
              disabledBackgroundColor: AppColors.lime.withValues(alpha: 0.45),
              disabledForegroundColor: AppColors.onLime,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: const StadiumBorder(),
              textStyle: GoogleFonts.ibmPlexSansArabic(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(
              switch (state.phase) {
                RacePhase.ready => 'ابدأ السباق',
                RacePhase.countdown => 'استعد…',
                RacePhase.running => 'السباق جارٍ',
                RacePhase.finished => 'ابدأ من جديد',
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// الكارت الأسود الضخم أعلى الفريم: الوقت المتبقي والعداد الضخم
/// وكبسولة الحالة، وشريطا تقدّم اللاعب والشبح، وسطر المسألة
/// الحالية وزر إنهاء السباق الأبيض.
class _RaceBoard extends StatelessWidget {
  const _RaceBoard({required this.state});

  /// حالة السباق الحالية التي يُرسم العداد والشريطان منها.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RaceCubit>();
    final problems = cubit.problems;
    final current = problems[state.currentProblemIndex];
    final counting = state.phase == RacePhase.countdown;

    // كبسولة حالة السباق في الطرف المقابل لعنوان الوقت: LIVE
    // الليمونية كما في الفريم، وتتغير تسميتها مع المرحلة.
    final (pillLabel, pillColor) = switch (state.phase) {
      RacePhase.ready || RacePhase.running => ('LIVE', AppColors.lime),
      RacePhase.countdown => ('استعد', AppColors.lavender),
      RacePhase.finished => ('انتهى', AppColors.lavender),
    };

    return BentoCard(
      color: AppColors.ink,
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الترويسة: «الوقت المتبقي» يمينًا وكبسولة الحالة مقابله.
          Row(
            children: [
              Expanded(
                child: Text(
                  'الوقت المتبقي',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white70,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    pillLabel,
                    style: GoogleFonts.cairo(
                      color: AppColors.onLime,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // العداد الضخم الأبيض بصيغة «04:12:38»، وأثناء العد
          // التنازلي يعرض رقم الانطلاق بدلًا منه. حجم الخط يتجاوب
          // مع عرض الشاشة حتى لا يلف العداد سطرين على الهاتف.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              counting
                  ? '${state.countdown}'
                  : _formatClock(state.remainingSeconds),
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontSize: MediaQuery.sizeOf(context).width < 640
                    ? 54
                    : MediaQuery.sizeOf(context).width < 900
                        ? 72
                        : 88,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 26),
          // شريط تقدّم اللاعب الليموني ثم شريط الشبح اللافندر.
          _RaceTrack(
            label: 'أنت',
            problemNumber: state.playerProblem,
            progress: state.playerProgress,
            color: AppColors.lime,
          ),
          const SizedBox(height: 22),
          _RaceTrack(
            label: 'الشبح',
            problemNumber: state.ghostProblem,
            progress: state.ghostProgress,
            color: AppColors.lavender,
          ),
          const SizedBox(height: 28),
          // السطر الأسفل: المسألة الحالية يمينًا وزر الإنهاء الأبيض
          // في الطرف المقابل، ويتحول بعد الانتهاء إلى «سباق جديد»
          // يعيد الشاشة لحالة الفريم الافتراضية.
          Wrap(
            spacing: 16,
            runSpacing: 14,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                'المسألة الحالية: ${current.topic} — ${current.code}',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (state.phase == RacePhase.finished)
                FilledButton(
                  onPressed: cubit.reset,
                  style: _whiteButtonStyle(),
                  child: const Text('سباق جديد'),
                )
              else
                FilledButton(
                  // الزر يعمل أثناء العد التنازلي والجري فقط؛ في حالة
                  // الفريم الافتراضية يظهر كما هو لكنه معطّل حتى يبدأ
                  // سباق فعلي.
                  onPressed:
                      state.phase == RacePhase.ready ? null : cubit.finish,
                  style: _whiteButtonStyle(),
                  child: const Text('إنهاء السباق'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// تنسيق الثواني بصيغة العداد «04:12:38» (ساعات:دقائق:ثوانٍ).
  String _formatClock(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(hours)}:${two(minutes)}:${two(seconds)}';
  }

  /// نمط الزر الأبيض الكبسولة داخل الكارت الأسود، ويبقى أبيض حتى
  /// وهو معطّل في حالة الفريم الافتراضية.
  ButtonStyle _whiteButtonStyle() => FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        disabledBackgroundColor: Colors.white,
        disabledForegroundColor: AppColors.ink,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      );
}

/// شريط تقدّم طرف واحد في السباق: التسمية ورقم المسألة فوق مسار
/// رمادي غامق، وجزء ملوّن يمتلئ من جهة البداية بمقبض دائري في طرفه.
class _RaceTrack extends StatelessWidget {
  const _RaceTrack({
    required this.label,
    required this.problemNumber,
    required this.progress,
    required this.color,
  });

  /// اسم الطرف: «أنت» أو «الشبح».
  final String label;

  /// رقم مسألته الحالية كما في «3 / 5».
  final int problemNumber;

  /// تقدّمه على المسار كنسبة بين صفر وواحد.
  final double progress;

  /// لون الجزء الممتلئ والمقبض (ليموني للاعب ولافندر للشبح).
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '$problemNumber / 5',
                style: GoogleFonts.cairo(
                  color: Colors.white70,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // المسار والمقبض: يُحسب موضع المقبض من عرض المسار الفعلي
        // حتى يقف دائمًا في طرف الجزء الممتلئ مهما كان العرض.
        LayoutBuilder(
          builder: (context, constraints) {
            const knobSize = 26.0;
            final fillWidth = constraints.maxWidth * progress.clamp(0.0, 1.0);
            return SizedBox(
              height: knobSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // المسار الرمادي الغامق بعرض الكارت كله.
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    top: (knobSize - 14) / 2,
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  // الجزء الممتلئ الملوّن من جهة البداية.
                  PositionedDirectional(
                    start: 0,
                    top: (knobSize - 14) / 2,
                    child: Container(
                      width: fillWidth,
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  // المقبض الدائري في طرف الجزء الممتلئ، بإطار أبيض
                  // يفصله عن المسار كما في الفريم.
                  PositionedDirectional(
                    start: (fillWidth - knobSize / 2)
                        .clamp(0.0, constraints.maxWidth - knobSize),
                    top: 0,
                    child: Container(
                      width: knobSize,
                      height: knobSize,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// كارت «تقرير السباق» الليموني الأضيق يمينًا: ثلاثة أسطر تلخّص
/// الأداء وزر أسود يفتح شاشة التحليل. قبل أي سباق يعرض دعوة
/// لبدء أول سباق، وبعد الانتهاء تُبنى الأسطر من النتيجة الفعلية.
class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.state, required this.fill});

  /// حالة السباق الحالية، وتقريرها إن انتهى سباق.
  final RaceState state;

  /// هل يملأ الكارت ارتفاع الصف الواسع بجانب قائمة المسائل؟ عندها
  /// فراغ مرن قبل الزر، وإلا ارتفاع طبيعي على الشاشات الضيقة.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final report = state.report;

    // أسطر التقرير: دعوة لبدء أول سباق قبل أي سباق، وأسطر مبنية
    // من النتيجة الفعلية بعد انتهاء سباق.
    final lines = report == null
        ? const [
            'لسه مفيش سباق خلص — ابدأ أول سباق شبح',
            'هتشوف هنا نتيجتك مقابل الشبح بعد الانتهاء',
            'كل سباق بيتسجل في حسابك تلقائيًا',
          ]
        : [
            report.playerWon
                ? 'كسبت السباق: حللت ${report.playerSolvedCount} من 5 مسائل'
                : 'الشبح سبقك: حللت ${report.playerSolvedCount} من 5 مسائل',
            'نقاطك ${report.playerPoints} مقابل ${report.ghostPoints} للشبح',
            'متوسط أول حل: ${report.averageFirstSolveMinutes} دقيقة',
          ];

    return BentoCard(
      color: AppColors.lime,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'تقرير السباق',
            style: GoogleFonts.cairo(
              color: AppColors.onLime,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          // أسطر التقرير، وكل سطر تسبقه نقطة سوداء صغيرة.
          for (final line in lines) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 9),
                  decoration: const BoxDecoration(
                    color: AppColors.onLime,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    line,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.onLime,
                      fontSize: 16,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          // فراغ مرن يدفع الزر إلى أسفل الكارت عندما يتساوى ارتفاعه
          // مع كارت قائمة المسائل بجانبه في الصف الواسع.
          if (fill) const Spacer(),
          const SizedBox(height: 8),
          // زر التقرير الكامل الأسود، وينقّل إلى شاشة التحليل.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton(
              onPressed: () => context.go(AppRoutes.analysis),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                shape: const StadiumBorder(),
                textStyle: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('التقرير الكامل'),
            ),
          ),
        ],
      ),
    );
  }
}

/// كارت «مسائل السباق» الأبيض الأوسع شمالًا: خمسة صفوف، في كل صف
/// رقم المسألة وكودها وموضوعها وشارة حالتها.
class _ProblemsCard extends StatelessWidget {
  const _ProblemsCard({required this.state});

  /// حالة السباق الحالية التي تُبنى منها شارات حالة المسائل.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final problems = context.read<RaceCubit>().problems;

    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'مسائل السباق',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          // صف لكل مسألة، وبين الصفوف فواصل رفيعة.
          for (var i = 0; i < problems.length; i++) ...[
            if (i > 0) Divider(height: 1, color: context.borderColor),
            _ProblemRow(
              index: i,
              problem: problems[i],
              state: state,
            ),
          ],
        ],
      ),
    );
  }
}

/// صف مسألة واحدة في قائمة مسائل السباق: دائرة الرقم، والكود،
/// والموضوع، وشارة الحالة (اتحلت ليمونية، أو جارية لافندر، أو
/// التالي رمادية، أو لم تُحل بعد انتهاء السباق).
class _ProblemRow extends StatelessWidget {
  const _ProblemRow({
    required this.index,
    required this.problem,
    required this.state,
  });

  /// ترتيب المسألة في القائمة بدءًا من صفر.
  final int index;

  /// بيانات المسألة: الكود والموضوع.
  final RaceProblem problem;

  /// حالة السباق الحالية لتحديد شارة هذه المسألة.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    // تحديد شارة الحالة من تقدّم اللاعب ومرحلة السباق: ما قبل
    // المسألة الحالية محلول، والحالية جارية، وما بعدها تالٍ،
    // وبعد انتهاء السباق تصبح غير المحلولة «لم تُحل».
    final (badgeLabel, badgeColor) = switch (state.phase) {
      RacePhase.finished => index < state.playerSolved
          ? ('اتحلت', AppColors.lime)
          : ('لم تُحل', context.surfaceAlt),
      _ => index < state.playerSolved
          ? ('اتحلت', AppColors.lime)
          : index == state.currentProblemIndex
              ? ('جارية', AppColors.lavender)
              : ('التالي', context.surfaceAlt),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          // دائرة رقم المسألة.
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // كود المسألة بخط Cairo العريض وباتجاه لاتيني.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              problem.code,
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // موضوع المسألة بلون ثانوي بجانب الكود، ويُكتب كفقرة
          // عربية الاتجاه حتى يستقر عند جهة البداية بجوار الكود.
          Expanded(
            child: Text(
              problem.topic,
              style: GoogleFonts.cairo(
                color: context.subText,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // شارة حالة المسألة.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badgeLabel,
              style: GoogleFonts.ibmPlexSansArabic(
                color: AppColors.onLime,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// محررا المنافسة المتوازية: محرر اللاعب القابل للكتابة والتسليم،
/// ومحرر الشبح الذي يظهر كوده حرفًا حرفًا على مسألة مختلفة.
class _DuelEditors extends StatelessWidget {
  const _DuelEditors({required this.state});

  /// حالة السباق الحالية.
  final RaceState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RaceCubit>();
    final playerProblem = cubit.problems.isEmpty
        ? null
        : cubit.problems[state.currentProblemIndex];
    final ghostProblem = state.ghostCurrentProblem;
    final player = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.t(
              'محررك — مسألتك ${playerProblem?.code ?? ''} ${playerProblem?.title ?? ''}',
              'Your editor — ${playerProblem?.code ?? ''}',
            ),
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.t(
              'اكتب الحل هنا ودوس تسليم المسألة عشان تتقدم. الشبح مش هيستناك.',
              'Write your solution and submit to advance. The ghost will not wait.',
            ),
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                key: ValueKey('player-${state.playerSolved}'),
                onChanged: cubit.setPlayerCode,
                maxLines: null,
                expands: true,
                enabled: state.phase == RacePhase.running,
                style: const TextStyle(
                  color: Color(0xFFF2F2EC),
                  fontFamily: 'monospace',
                  fontSize: 14,
                  height: 1.6,
                ),
                decoration: InputDecoration(
                  hintText: '// write your solution here\n// cout << answer;',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: state.phase == RacePhase.running
                      ? () {
                          final ok = state.playerCode.contains('cout') ||
                              state.playerCode.contains('print');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? context.t(
                                        'تشغيل محاكاة: الكود فيه طباعة ناتج، جاهز للتسليم.',
                                        'Simulation run: output found, ready to submit.',
                                      )
                                    : context.t(
                                        'تشغيل محاكاة: لسه مفيش طباعة ناتج في الكود.',
                                        'Simulation run: no output statement yet.',
                                      ),
                              ),
                            ),
                          );
                        }
                      : null,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(context.t('تشغيل', 'Run')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: state.phase == RacePhase.running
                      ? () {
                          final ok = cubit.submitPlayerProblem();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? context.t(
                                        'برافو! تقدمت مسألة. كمل قبل الشبح.',
                                        'Great! You advanced. Keep going.',
                                      )
                                    : context.t(
                                        'اكتب حلًا فيه طباعة ناتج الأول وبعدين سلّم.',
                                        'Write a solution that prints an answer first.',
                                      ),
                              ),
                            ),
                          );
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.onLime,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.rocket_launch_rounded),
                  label: Text(
                    context.t('تسليم المسألة والتقدم', 'Submit & advance'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final ghost = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF242424),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.lavender, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.visibility_rounded, color: AppColors.lavender),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.t(
                    'محرر الشبح لايف — مسألته ${ghostProblem?.code ?? ''} ${ghostProblem?.title ?? ''}',
                    'Ghost editor live — ${ghostProblem?.code ?? ''}',
                  ),
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  state.phase == RacePhase.running
                      ? context.t('بيكتب الآن', 'Typing now')
                      : context.t('جاهز', 'Ready'),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: AppColors.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.t(
              'سرعة كتابته على حسب مستواك المختار: مبتدئ بالراحة، متوسط أسرع، متقدم سريع جدًا.',
              'Typing speed matches your level: beginner slow, intermediate faster, advanced very fast.',
            ),
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 13.5,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 230,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: SingleChildScrollView(
                  reverse: true,
                  child: SelectableText(
                    state.phase == RacePhase.ready
                        ? '// ghost is waiting for the race to start...'
                        : state.ghostVisibleCode,
                    style: const TextStyle(
                      color: Color(0xFFD9F24F),
                      fontFamily: 'monospace',
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: state.ghostCodeProgress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            backgroundColor: Colors.white12,
            color: AppColors.lavender,
          ),
          const SizedBox(height: 8),
          Text(
            context.t(
              'اكتمال كود الشبح الحالي ${(state.ghostCodeProgress * 100).round()}٪ — نقاطك ${state.playerPoints} مقابل نقاطه ${state.ghostPoints}',
              'Ghost code ${(state.ghostCodeProgress * 100).round()}% — your points ${state.playerPoints} vs ghost ${state.ghostPoints}',
            ),
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [player, const SizedBox(height: 20), ghost],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: player),
              const SizedBox(width: 20),
              Expanded(child: ghost),
            ],
          ),
        );
      },
    );
  }
}
