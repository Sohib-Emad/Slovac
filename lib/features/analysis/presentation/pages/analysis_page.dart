// شاشة تحليل الأداء (Analysis)، منفَّذة على فريم Figma
// «05 Analysis — Miron Amgad» (1440×1024).
//
// التخطيط كما في الفريم: هيكل التطبيق المشترك، ثم صف أربعة كروت
// بيضاء صغيرة (أقوى موضوع، ومتوسط الوقت، ومتوسط المحاولات، ونسبة
// القبول)، ثم كارتان كبيران: «نشاط آخر 8 أسابيع» يمينًا بشبكة نقاط
// لافندر، و«قوتك حسب الموضوع» شمالًا وهو الأوسع بأشرطة تقدم، وأسفل
// الكل بانر أسود للخلاصة مع زر ليموني يفتح شاشة التدريب.
//
// محدد الفترة (أسبوع/شهر/الكل) كبسولة صغيرة بجانب العنوان عبر
// خاصية meta في الهيكل المشترك، حتى لا يزاحم كروت الفريم؛ وعلى
// الشاشات الضيقة ينتقل إلى أعلى المحتوى. أرقام فترة «شهر» هي
// أرقام الفريم، وتتغير الأرقام فعليًّا عند تبديل الفترة.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../domain/entities/analysis_report.dart';
import '../cubit/analysis_cubit.dart';
import '../../domain/repositories/analysis_repository.dart';

/// نقطة دخول شاشة التحليل: تنشئ الـ Cubit الذي يبدأ تحميل تقرير
/// فترة «شهر» فور فتح الشاشة، وتعرض جسم الشاشة بداخله.
class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key, this.repository});

  /// مصدر البيانات؛ null يعني مستودع Supabase الحقيقي،
  /// والتيستات تمرّر مستودعها التجريبي هنا.
  final AnalysisRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => repository == null
            ? AnalysisCubit()
            : AnalysisCubit(repository: repository!),
        child: const _AnalysisView(),
      );
}

/// جسم الشاشة داخل هيكل التطبيق المشترك، ويعيد البناء مع كل حالة
/// جديدة من الـ Cubit (تحميل أو خطأ أو تقرير جاهز).
class _AnalysisView extends StatelessWidget {
  const _AnalysisView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalysisCubit, AnalysisState>(
      builder: (context, state) {
        // على الشاشات الواسعة يقف محدد الفترة بجانب العنوان عبر
        // meta، وعلى الضيقة ينتقل إلى أعلى المحتوى حتى لا يضغط
        // العنوان أو يفيض خارج الشاشة.
        final wide = MediaQuery.sizeOf(context).width >= 760;
        final periodSelector = _PeriodSelector(
          selected: state.period,
          onSelected: context.read<AnalysisCubit>().setPeriod,
        );

        // اختيار المحتوى بحسب الحالة: مؤشر تحميل عند أول جلب، أو
        // رسالة خطأ مع إعادة محاولة، أو كروت الفريم عند وصول التقرير.
        // عند تبديل الفترة يبقى التقرير السابق ظاهرًا حتى يصل الجديد.
        final Widget body;
        if (state.report == null && state.loading) {
          body = const Padding(
            padding: EdgeInsets.all(64),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (state.report == null) {
          body = Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              children: [
                Text(
                  state.error ?? 'تعذّر تحميل التحليل. حاول مرة أخرى.',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.read<AnalysisCubit>().load(),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          );
        } else {
          body = _AnalysisContent(report: state.report!);
        }

        return AppShell(
          activeRoute: AppRoutes.analysis,
          title: 'أنت هنا: تحليل أدائك',
          // الوصف يذكر عدد محاولات التقرير الحالي، وقبل وصوله يعرض
          // رقم فترة «شهر» الافتراضية كما في الفريم.
          subtitle:
              'من آخر ${state.report?.attemptsCount ?? 0} محاولة: قوي في إيه، ضعيف في إيه، وخطوتك التالية في الأسفل',
          meta: wide ? periodSelector : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!wide) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: periodSelector,
                ),
                const SizedBox(height: 18),
              ],
              body,
            ],
          ),
        );
      },
    );
  }
}

/// محدد فترة التقرير: كبسولة بيضاء فيها ثلاث كبسولات صغيرة
/// (أسبوع/شهر/الكل)، والمختارة منها سوداء بنص أبيض.
class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.selected, required this.onSelected});

  /// الفترة المختارة حاليًّا.
  final AnalysisPeriod selected;

  /// يُستدعى عند اختيار فترة جديدة فيعيد الـ Cubit تحميل التقرير.
  final ValueChanged<AnalysisPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    // تسميات الفترات بترتيب ظهورها من اليمين في RTL.
    const labels = <AnalysisPeriod, String>{
      AnalysisPeriod.week: 'أسبوع',
      AnalysisPeriod.month: 'شهر',
      AnalysisPeriod.all: 'الكل',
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
          for (final entry in labels.entries)
            Material(
              color: entry.key == selected ? AppColors.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                onTap: () => onSelected(entry.key),
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  child: Text(
                    entry.value,
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: entry.key == selected
                          ? Colors.white
                          : context.subText,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// محتوى الفريم نفسه: صف الكروت الأربعة، ثم كارتا النشاط والقوة،
/// ثم بانر الخلاصة الأسود.
class _AnalysisContent extends StatelessWidget {
  const _AnalysisContent({required this.report});

  /// التقرير الجاهز الذي تُرسم أرقامه في الكروت.
  final AnalysisReport report;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StatCardsRow(report: report),
        const SizedBox(height: 20),
        // الكارتان الكبيران: النشاط يمينًا والقوة شمالًا وهي الأوسع
        // كما في الفريم، ويترتبان عموديًّا على الشاشات الضيقة.
        LayoutBuilder(
          builder: (context, constraints) {
            final wideRow = constraints.maxWidth >= 900;
            final activity = _ActivityCard(report: report, fill: wideRow);
            final strength = _TopicStrengthCard(report: report, fill: wideRow);
            if (constraints.maxWidth < 900) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  activity,
                  const SizedBox(height: 20),
                  strength,
                ],
              );
            }
            // في RTL أول عنصر هو الأيمن: كارت النشاط أولًا بوزن أصغر،
            // ثم كارت القوة الأوسع شمالًا. ارتفاع الصف ثابت محسوب
            // من ارتفاع كارت القوة الطبيعي، وفراغ مرن داخل الكارتين
            // يمتص فروق الارتفاع فيتساويان كما في الفريم.
            return SizedBox(
              height: 432,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 5, child: activity),
                  const SizedBox(width: 20),
                  Expanded(flex: 7, child: strength),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        _SummaryBanner(report: report),
      ],
    );
  }
}

/// صف الكروت الإحصائية الأربعة أعلى الفريم، متساوية العرض على
/// الشاشات الواسعة، وفي صفين على المتوسطة، وعموديًّا على أضيقها.
class _StatCardsRow extends StatelessWidget {
  const _StatCardsRow({required this.report});

  /// التقرير الذي تُؤخذ منه قيم الكروت الأربعة وشاراتها.
  final AnalysisReport report;

  @override
  Widget build(BuildContext context) {
    // الكروت بترتيب الفريم من اليمين: أقوى موضوع، ومتوسط الوقت،
    // ومتوسط المحاولات، ونسبة القبول.
    final cards = <Widget>[
      _StatCard(
        label: 'أقوى موضوع',
        value: report.strongestTopic,
        badge: '${report.strongestScore}%',
        badgeColor: AppColors.lime,
      ),
      _StatCard(
        label: 'متوسط الوقت',
        value: '${report.averageMinutes}m',
        badge: 'للمسألة',
        badgeColor: context.surfaceAlt,
      ),
      _StatCard(
        label: 'متوسط المحاولات',
        // رقم عشري واحد دائمًا كما في الفريم (1.8).
        value: report.averageAttempts.toStringAsFixed(1),
        badge: 'لكل مسألة',
        badgeColor: AppColors.lavender,
      ),
      _StatCard(
        label: 'نسبة القبول',
        value: '${report.acceptanceRate}%',
        badge: '+${report.acceptanceDeltaPercent}%',
        badgeColor: AppColors.lime,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // عدد الأعمدة بحسب العرض المتاح: أربعة، فاثنان، فواحد.
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 340
                ? 2
                : 1;
        const gap = 20.0;
        final cardWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}

/// كارت إحصائية صغير: عنوان رمادي، وقيمة ضخمة بخط Cairo، وشارة ملوّنة.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.badge,
    required this.badgeColor,
  });

  /// عنوان الإحصائية (مثل «أقوى موضوع»).
  final String label;

  /// القيمة المعروضة بخط ضخم (مثل «DP» أو «24m» أو «68%»).
  final String value;

  /// نص الشارة الصغيرة أسفل القيمة.
  final String badge;

  /// لون خلفية الشارة.
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          // القيمة لاتينية الاتجاه دائمًا حتى لا تنعكس وحدتها أو علامتها.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 46,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(999),
            ),
            // اتجاه لاتيني حتى لا تنعكس علامة النسبة مثل «+6%».
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                badge,
                style: GoogleFonts.ibmPlexSansArabic(
                  color: AppColors.onLime,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// كارت «نشاط آخر 8 أسابيع»: شبكة نقاط بدرجات اللافندر، كل عمود
/// أسبوع وكل نقطة يوم تدريب، وكبسولة ليمونية بسلسلة الأيام.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.report, required this.fill});

  /// التقرير الذي تُؤخذ منه مستويات النشاط وطول السلسلة.
  final AnalysisReport report;

  /// هل يملأ الكارت ارتفاع الصف الواسع؟ عندها فراغ مرن قبل سطر
  /// الشرح الأسفل، وإلا مسافة ثابتة على الشاشات الضيقة.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الترويسة: العنوان يمينًا وكبسولة السلسلة الليمونية مقابله.
          Row(
            children: [
              Expanded(
                child: Text(
                  'نشاط آخر 8 أسابيع',
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'سلسلة ${report.streakDays} يوم',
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
          const SizedBox(height: 22),
          // شبكة النقاط تملأ عرض الكارت، وكل نقطة تكبر مع العرض.
          _Heatmap(levels: report.activityLevels),
          if (fill) const Spacer() else const SizedBox(height: 18),
          if (fill) const SizedBox(height: 18),
          Text(
            'كل نقطة = يوم تدريب',
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// شبكة نقاط النشاط: 8 أعمدة (أسابيع) في 7 صفوف (أيام)، ولون كل
/// نقطة درجة من اللافندر بحسب مستوى نشاط ذلك اليوم.
class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.levels});

  /// مستويات النشاط من صفر إلى ثلاثة، أسبوعًا بعد أسبوع (56 قيمة).
  final List<int> levels;

  /// لون نقطة بحسب مستواها: رمادي فاتح لليوم الخالي، ثم درجات
  /// لافندر متزايدة حتى اللافندر العميق لأكثف أيام التدريب.
  Color _dotColor(BuildContext context, int level) => switch (level) {
        0 => context.surfaceAlt,
        1 => AppColors.lavender.withValues(alpha: 0.38),
        2 => AppColors.lavender.withValues(alpha: 0.72),
        _ => AppColors.lavenderDeep,
      };

  @override
  Widget build(BuildContext context) {
    // الأعمدة بترتيب الأسابيع من الأقدم يمينًا إلى الأحدث شمالًا،
    // وهو ترتيب RTL الطبيعي لأول عنصر في الصف.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var week = 0; week < 8; week++)
          Column(
            children: [
              for (var day = 0; day < 7; day++) ...[
                if (day > 0) const SizedBox(height: 9),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _dotColor(context, levels[week * 7 + day]),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

/// كارت «قوتك حسب الموضوع» الأوسع شمال الفريم: خمسة أشرطة تقدم
/// ملوّنة بنسب إتقان الموضوعات.
class _TopicStrengthCard extends StatelessWidget {
  const _TopicStrengthCard({required this.report, required this.fill});

  /// التقرير الذي تُؤخذ منه موضوعات القوة ونسبها.
  final AnalysisReport report;

  /// هل يملأ الكارت ارتفاع الصف الواسع؟ عندها فراغ مرن أسفل
  /// الأشرطة يمتص فروق الارتفاع، وإلا ارتفاع طبيعي على الضيقة.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    // ألوان الأشرطة بالترتيب كما في الفريم: لافندر، فليموني، فأسود،
    // ثم رمادي للموضوعين الأخيرين.
    final barColors = <Color>[
      AppColors.lavender,
      AppColors.lime,
      AppColors.ink,
      context.subText,
      context.subText,
    ];

    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'قوتك حسب الموضوع',
            style: GoogleFonts.cairo(
              color: context.text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          // حالة فارغة حقيقية قبل أول تسليم بدل أشرطة وهمية.
          if (report.topics.isEmpty)
            Text(
              'لسه مفيش مواضيع اتدربت عليها — أول مسألة تحلها '
              'هتظهر قوتك هنا.',
              style: GoogleFonts.ibmPlexSansArabic(
                color: context.subText,
                fontSize: 15,
                height: 1.7,
              ),
            ),
          // شريط لكل موضوع بمسافة ثابتة بينها.
          for (var i = 0; i < report.topics.length; i++) ...[
            if (i > 0) const SizedBox(height: 20),
            _TopicBar(
              topic: report.topics[i],
              color: barColors[i % barColors.length],
            ),
          ],
          if (fill) const Spacer(),
        ],
      ),
    );
  }
}

/// شريط تقدم موضوع واحد: الاسم والنسبة فوق شريط ملوّن يمتلئ من
/// جهة البداية (اليمين في RTL) بقدر نسبة الإتقان.
class _TopicBar extends StatelessWidget {
  const _TopicBar({required this.topic, required this.color});

  /// بيانات الموضوع: الاسم ونسبة الإتقان.
  final AnalysisTopic topic;

  /// لون الجزء الممتلئ من الشريط.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // اسم الموضوع عند جهة البداية (اليمين في RTL)، ويُكتب
            // كفقرة عربية الاتجاه حتى يستقر عند البداية لا عند النسبة.
            Expanded(
              child: Text(
                topic.name,
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '${topic.score}%',
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // مسار رمادي فاتح وجزء ملوّن بعرض النسبة من جهة البداية.
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Container(
                  height: 13,
                  decoration: BoxDecoration(
                    color: context.surfaceAlt,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: constraints.maxWidth * topic.score / 100,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// البانر الأسود أسفل الشاشة: «الخلاصة» ونصها الأبيض، وزر ليموني
/// «شوف الخطة» ينقّل إلى شاشة التدريب.
class _SummaryBanner extends StatelessWidget {
  const _SummaryBanner({required this.report});

  /// التقرير الذي يُؤخذ منه نص الخلاصة.
  final AnalysisReport report;

  @override
  Widget build(BuildContext context) {
    // نصا البانر: العنوان الأبيض العريض والخلاصة تحته بلون أهدأ.
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'خطوتك التالية من التحليل',
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          report.summary,
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white70,
            fontSize: 16,
            height: 1.7,
          ),
        ),
      ],
    );

    // زر الخطة الليموني، وينقّل إلى شاشة التدريب.
    final planButton = FilledButton(
      onPressed: () => context.go(AppRoutes.training),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.onLime,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: const Text('افتح خطة تدريبك'),
    );

    return BentoCard(
      color: AppColors.ink,
      padding: const EdgeInsets.all(28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // على العرض الواسع: النص يمينًا والزر في الطرف المقابل
          // كما في الفريم؛ وعلى الضيق يترتب الزر تحت النص.
          if (constraints.maxWidth >= 700) {
            return Row(
              children: [
                Expanded(child: texts),
                const SizedBox(width: 24),
                planButton,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              texts,
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: planButton,
              ),
            ],
          );
        },
      ),
    );
  }
}
