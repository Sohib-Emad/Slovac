// شاشة لوحة التدريب (Dashboard)، منفَّذة على فريم Figma
// «04 Dashboard — Miron Amgad» (1440×1024).
//
// التخطيط كما في الفريم: هيكل التطبيق المشترك (سايدبار أسود شمالًا
// وشريط علوي)، ثم في المحتوى: يمينًا كارتان أبيضان صغيران («أسرع حل»
// و«الدقة») وتحتهما كارت أسود عريض («تحليل الأداء» بأعمدة النشاط)،
// وشمالًا كارت أبيض طويل («مسائل اتحلت» برقم ضخم وثلاث دوائر ملوّنة
// متداخلة للموضوعات وشريطا تقدم)، وأسفل الكل بانر ليموني للجلسة
// القادمة. على الشاشات الضيقة تترتب الكروت عموديًّا بنفس الترتيب.
//
// البيانات تأتي من [DashboardCubit] عبر مستودع تجريبي حاليًّا،
// والشاشة ترسم الحالات الثلاث: تحميل، وخطأ مع إعادة محاولة، ومحتوى.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/l10n/app_locale.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_shell.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../../learning/data/repositories/supabase_learning_repository.dart';
import '../../../learning/domain/entities/learning_lesson.dart';
import '../../../learning/domain/repositories/learning_repository.dart';
import '../cubit/dashboard_cubit.dart';

/// نقطة دخول شاشة لوحة التدريب: تنشئ الـ Cubit الذي يبدأ تحميل
/// لقطة الملخّص فور فتح الشاشة، وتعرض جسم الشاشة بداخله.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.repository, this.learningRepository});

  /// مصدر البيانات؛ null يعني مستودع Supabase الحقيقي،
  /// والتيستات تمرّر مستودعها التجريبي هنا.
  final DashboardRepository? repository;

  /// مصدر دروس المسار لبطاقة الدرس التالي؛ يُحقن في التيستات فقط.
  final LearningRepository? learningRepository;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => repository == null
            ? DashboardCubit()
            : DashboardCubit(repository: repository!),
        child: _DashboardView(learningRepository: learningRepository),
      );
}

/// جسم الشاشة داخل هيكل التطبيق المشترك، ويعيد البناء مع كل حالة
/// جديدة من الـ Cubit (تحميل أو خطأ أو بيانات جاهزة).
class _DashboardView extends StatelessWidget {
  const _DashboardView({this.learningRepository});

  final LearningRepository? learningRepository;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        // اختيار المحتوى بحسب الحالة: مؤشر تحميل، أو رسالة خطأ مع
        // زر إعادة محاولة، أو كروت الفريم عند وصول البيانات.
        final Widget body;
        if (state.loading && state.snapshot == null) {
          body = const Padding(
            padding: EdgeInsets.all(64),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (state.snapshot == null) {
          body = Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              children: [
                Text(
                  state.error ?? 'تعذّر تحميل البيانات. حاول مرة أخرى.',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: context.text,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: context.read<DashboardCubit>().load,
                  child: Text(context.t('إعادة المحاولة', 'Retry')),
                ),
              ],
            ),
          );
        } else {
          body = _DashboardContent(
            data: state.snapshot!,
            learningRepository: learningRepository,
          );
        }

        return AppShell(
          activeRoute: AppRoutes.dashboard,
          title:
              context.t('أنت هنا: لوحة تدريبك', 'You are here: your training'),
          subtitle: context.t(
            'خطوتك التالية في الأعلى، وأرقامك تحتها بمعنى كل رقم',
            'Your next step is on top; your numbers and their meaning below',
          ),
          child: body,
        );
      },
    );
  }
}

/// محتوى الفريم نفسه: صف الكروت الرئيسي ثم بانر الجلسة القادمة.
///
/// على العرض الواسع يقف الكارت الأبيض الطويل شمالًا وبجانبه يمينًا
/// الكارتان الصغيران والكارت الأسود، وعلى العرض الضيق تترتب الكروت
/// عموديًّا: الصغيران، فالأسود، فالطويل، ثم البانر.
class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.data, this.learningRepository});

  final LearningRepository? learningRepository;

  /// لقطة الملخّص الجاهزة التي تُرسم أرقامها في الكروت.
  final DashboardSnapshot data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // نقطة التحوّل: دون 900 بكسل لا يتّسع الصف لعمودين مريحين.
        final wide = constraints.maxWidth >= 900;
        final banner = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NextLessonCard(repository: learningRepository),
            _NextSessionBanner(data: data),
          ],
        );

        if (!wide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              banner,
              const SizedBox(height: 20),
              _SmallStatsRow(data: data),
              const SizedBox(height: 20),
              _PerformanceCard(data: data, fill: false),
              const SizedBox(height: 20),
              _SolvedCard(data: data, fill: false),
            ],
          );
        }

        // في RTL أول عنصر في الصف هو الأيمن: عمود الكارتين الصغيرين
        // والكارت الأسود يمينًا، والكارت الطويل شمالًا كما في الفريم.
        // ارتفاع الصف محسوب من ارتفاع الكارت الطويل الطبيعي (وفيه
        // عنقود الدوائر الذي يصغر تناسبيًّا مع عرض الكارت)، فيتمدّد
        // الكارت الأسود ليملأ الفراغ تحت الكارتين الصغيرين، ويمتص
        // فراغ مرن داخل الكارت الطويل أي فروق بسيطة في ارتفاع النص.
        final tallInnerWidth = (constraints.maxWidth - 20) * 5 / 12 - 56;
        final circleScale = (tallInnerWidth / 370).clamp(0.72, 1.0);
        final rowHeight = 355 + 300 * circleScale;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            banner,
            const SizedBox(height: 20),
            SizedBox(
              height: rowHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SmallStatsRow(data: data),
                        const SizedBox(height: 20),
                        Expanded(
                          child: _PerformanceCard(data: data, fill: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 5,
                    child: _SolvedCard(data: data, fill: true),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// صف الكارتين الأبيضين الصغيرين أعلى يمين الفريم:
/// «أسرع حل» بشارة لافندر، و«الدقة» بشارة ليمونية.
class _SmallStatsRow extends StatelessWidget {
  const _SmallStatsRow({required this.data});

  /// لقطة الملخّص التي تُؤخذ منها قيمتا الكارتين وشارتاهما.
  final DashboardSnapshot data;

  @override
  Widget build(BuildContext context) {
    // في RTL أول كارت يظهر يمينًا: «أسرع حل» ثم «الدقة» كما في الفريم.
    final cards = <Widget>[
      _StatCard(
        label: context.t('أسرع حل مقبول', 'Fastest accepted solve'),
        meaning: context.t(
          'أقل زمن تنفيذ لحل AC سجلته',
          'Lowest runtime of an accepted solve',
        ),
        // زمن أسرع حل برقمين عشريين ووحدة ثانية لاتينية كما في الفريم.
        value: '${data.fastestSeconds.toStringAsFixed(2)}s',
        badge: 'AC',
        badgeColor: AppColors.lavender,
      ),
      _StatCard(
        label: context.t('دقة تسليماتك', 'Your submission accuracy'),
        meaning: context.t(
          'نسبة تسليماتك المقبولة من كل تسليماتك',
          'Accepted share of all your submissions',
        ),
        value: '${data.accuracy}%',
        badge: '+${data.accuracyDeltaPercent}%',
        badgeColor: AppColors.lime,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        // على أضيق الشاشات يقف الكارتان فوق بعضهما حتى لا ينضغط الرقم.
        if (constraints.maxWidth < 330) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [cards[0], const SizedBox(height: 20), cards[1]],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 20),
              Expanded(child: cards[1]),
            ],
          ),
        );
      },
    );
  }
}

/// كارت إحصائية صغير: عنوان رمادي، ورقم ضخم بخط Cairo، وشارة ملوّنة.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.meaning,
    required this.value,
    required this.badge,
    required this.badgeColor,
  });

  /// معنى الرقم بجملة قصيرة حتى لا يكون رقمًا مبهمًا.
  final String meaning;

  /// عنوان الإحصائية (مثل «أسرع حل»).
  final String label;

  /// القيمة المعروضة برقم ضخم (مثل «0.42s» أو «78%»).
  final String value;

  /// نص الشارة الصغيرة أسفل الرقم (مثل «AC» أو «+10%»).
  final String badge;

  /// لون خلفية الشارة من ألوان الهوية.
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          // الرقم لاتيني الاتجاه دائمًا حتى لا تنعكس وحدته أو علامته،
          // ويصغر تناسبيًّا على الكروت الضيقة بدل أن يفيض أو يلف.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                style: GoogleFonts.cairo(
                  color: context.text,
                  fontSize: 54,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            meaning,
            style: GoogleFonts.ibmPlexSansArabic(
              color: context.subText,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          _Badge(label: badge, color: badgeColor),
        ],
      ),
    );
  }
}

/// الكارت الأسود العريض «تحليل الأداء»: رقمان أبيضان كبيران
/// (قوة الحل وساعات تدريب الأسبوع) وأعمدة نشاط الأيام الستة.
class _PerformanceCard extends StatelessWidget {
  const _PerformanceCard({required this.data, required this.fill});

  /// لقطة الملخّص التي تُؤخذ منها الأرقام ونسب أعمدة النشاط.
  final DashboardSnapshot data;

  /// هل يملأ الكارت ارتفاعًا محددًا من الصف الواسع؟ عندها تتمدد
  /// منطقة الأعمدة، وإلا تأخذ ارتفاعًا ثابتًا على الشاشات الضيقة.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    // تحويل دقائق الأسبوع إلى صيغة الفريم «7h 15m».
    final hours = data.weeklyMinutes ~/ 60;
    final minutes = data.weeklyMinutes % 60;

    return BentoCard(
      color: AppColors.ink,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الترويسة: العنوان أبيض يمينًا، وكبسولة «أسبوعي» رمادية
          // غامقة في الطرف المقابل كما في الفريم.
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('تحليل الأداء', 'Performance Analysis'),
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  context.t('أسبوعي', 'Weekly'),
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // الرقمان الكبيران جنبًا إلى جنب، وكل رقم تحته وصفه.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _DarkNumber(
                  value: '${data.solutionStrength}%',
                  label: context.t('قوة الحل: نسبة قبول تسليماتك',
                      'Solve strength: acceptance rate'),
                ),
              ),
              Expanded(
                child: _DarkNumber(
                  value: '${hours}h ${minutes}m',
                  label: context.t(
                      'وقت تدريبك هذا الأسبوع', 'Your training time this week'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          // أعمدة النشاط تملأ باقي ارتفاع الكارت عند تمدّده في الصف
          // الواسع، وبارتفاع ثابت مريح على الشاشات الضيقة.
          if (fill)
            Expanded(child: _ActivityChart(values: data.activity))
          else
            SizedBox(
              height: 170,
              child: _ActivityChart(values: data.activity),
            ),
        ],
      ),
    );
  }
}

/// رقم أبيض كبير ووصفه الرمادي تحته، داخل الكارت الأسود.
class _DarkNumber extends StatelessWidget {
  const _DarkNumber({required this.value, required this.label});

  /// القيمة المعروضة (مثل «85%» أو «7h 15m»).
  final String value;

  /// وصف القيمة أسفلها (مثل «قوة الحل»).
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // القيمة تصغر تناسبيًّا على الشاشات الضيقة بدل أن تلف سطرين
        // مثل «7h 15m» على الهاتف.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: GoogleFonts.cairo(
                color: Colors.white,
                fontSize: 52,
                fontWeight: FontWeight.w900,
                height: 1.1,
              ),
            ),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white60,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

/// أعمدة نشاط الأسبوع الستة داخل الكارت الأسود.
///
/// الأعمدة رمادية غامقة، وأطولها ليموني والذي يليه مباشرة لافندر
/// كما في الفريم، وكلها مستديرة الحواف ومصطفّة على خط قاعدة واحد.
class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.values});

  /// نسب ارتفاع الأعمدة بين صفر وواحد، بترتيب الأيام.
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    // تحديد أطول عمود لتلوينه بالليموني، والذي يليه باللافندر.
    // بلا أي نشاط (كل القيم صفر) لا يُلوَّن أي عمود حتى لا يبدو
    // وكأن هناك نشاطًا وهميًا.
    var tallest = -1;
    for (var i = 0; i < values.length; i++) {
      if (values[i] > 0 && (tallest < 0 || values[i] > values[tallest])) {
        tallest = i;
      }
    }
    final lavenderIndex =
        tallest >= 0 && tallest + 1 < values.length ? tallest + 1 : -1;

    return LayoutBuilder(
      builder: (context, constraints) {
        // ارتفاع منطقة الأعمدة: المتاح فعليًّا، وبحد أدنى حتى لا
        // تنكمش الأعمدة على الشاشات القصيرة، وبحد أقصى حتى لا
        // تتمدد بلا داعٍ على الشاشات الطويلة.
        final chartHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight.clamp(120.0, 220.0)
            : 160.0;
        return SizedBox(
          height: chartHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Container(
                      // حد أدنى للارتفاع حتى يظل أضعف يوم ظاهرًا.
                      height: 26 + (chartHeight - 26) * values[i],
                      decoration: BoxDecoration(
                        color: i == tallest
                            ? AppColors.lime
                            : i == lavenderIndex
                                ? AppColors.lavender
                                : Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// الكارت الأبيض الطويل شمال الفريم: «مسائل اتحلت» ورقم ضخم وشارة
/// نمو، وثلاث دوائر ملوّنة متداخلة للموضوعات، وشريطا تقدم أسفله.
class _SolvedCard extends StatelessWidget {
  const _SolvedCard({required this.data, required this.fill});

  /// لقطة الملخّص التي تُؤخذ منها الأرقام والموضوعات.
  final DashboardSnapshot data;

  /// هل يملأ الكارت ارتفاع الصف الواسع؟ عندها فراغ مرن قبل شريطي
  /// التقدم يمتص فروق الارتفاع، وإلا مسافة ثابتة على الشاشات الضيقة.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    // ألوان شريطي التقدم بالترتيب كما في الفريم: لافندر ثم أسود.
    const barColors = [AppColors.lavender, AppColors.ink];

    return BentoCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // الترويسة: العنوان يمينًا وشارة النمو الليمونية مقابله.
          Row(
            children: [
              Expanded(
                child: Text(
                  context.t('مسائل حللتها وقُبلت',
                      'Solved & accepted'),
                  style: GoogleFonts.cairo(
                    color: context.text,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _Badge(
                label: '+${data.solvedDeltaPercent}%',
                color: AppColors.lime,
              ),
            ],
          ),
          const SizedBox(height: 8),
          // الرقم الضخم الذي يتصدّر الكارت كما في الفريم.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${data.solved}',
              style: GoogleFonts.cairo(
                color: context.text,
                fontSize: 92,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // الدوائر الثلاث المتداخلة في وسط الكارت.
          _TopicCircles(topics: data.topics),
          if (fill) const Spacer() else const SizedBox(height: 24),
          if (fill) const SizedBox(height: 24),
          // شريطا تقدم أول موضوعين أسفل الكارت.
          for (var i = 0; i < 2 && i < data.topics.length; i++) ...[
            if (i > 0) const SizedBox(height: 18),
            _TopicBar(topic: data.topics[i], color: barColors[i]),
          ],
        ],
      ),
    );
  }
}

/// ثلاث دوائر ملوّنة متداخلة تعرض توزيع المسائل على الموضوعات:
/// لافندر كبيرة لأول موضوع، وسوداء متوسطة للثاني بنص أبيض،
/// وليمونية صغيرة للثالث، وكل دائرة فيها العدد واسم الموضوع.
class _TopicCircles extends StatelessWidget {
  const _TopicCircles({required this.topics});

  /// الموضوعات الثلاثة بترتيب الدوائر من الأكبر إلى الأصغر.
  final List<TopicProgress> topics;

  @override
  Widget build(BuildContext context) {
    // ألوان الدوائر بالترتيب كما في الفريم.
    const colors = [AppColors.lavender, AppColors.ink, AppColors.lime];
    // ألوان النص داخل كل دائرة: داكن على الفاتح، وأبيض على السوداء.
    const textColors = [AppColors.ink, Colors.white, AppColors.onLime];

    return LayoutBuilder(
      builder: (context, constraints) {
        // تصغير العنقود كله تناسبيًّا على الكروت الأضيق من الفريم
        // حتى لا تفيض الدوائر خارج حدود الكارت على الهاتف.
        final scale = (constraints.maxWidth / 370).clamp(0.72, 1.0);
        double s(double value) => value * scale;

        return SizedBox(
          height: s(300),
          child: Stack(
            children: [
              // الدائرة اللافندر الكبيرة أعلى اليمين.
              Positioned(
                right: s(24),
                top: 0,
                child: _Circle(
                  topic: topics[0],
                  diameter: s(230),
                  color: colors[0],
                  textColor: textColors[0],
                  numberSize: s(56),
                ),
              ),
              // الدائرة السوداء المتوسطة تتداخل معها من الشمال.
              Positioned(
                left: 0,
                top: s(78),
                child: _Circle(
                  topic: topics[1],
                  diameter: s(176),
                  color: colors[1],
                  textColor: textColors[1],
                  numberSize: s(44),
                ),
              ),
              // الدائرة الليمونية الصغيرة في المقدمة أسفل الوسط.
              Positioned(
                left: s(118),
                bottom: 0,
                child: _Circle(
                  topic: topics[2],
                  diameter: s(126),
                  color: colors[2],
                  textColor: textColors[2],
                  numberSize: s(34),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// دائرة موضوع واحدة: العدد بخط Cairo عريض واسم الموضوع تحته.
class _Circle extends StatelessWidget {
  const _Circle({
    required this.topic,
    required this.diameter,
    required this.color,
    required this.textColor,
    required this.numberSize,
  });

  /// بيانات الموضوع المعروض داخل الدائرة.
  final TopicProgress topic;

  /// قطر الدائرة بالبكسل.
  final double diameter;

  /// لون خلفية الدائرة.
  final Color color;

  /// لون النص داخل الدائرة بما يناسب خلفيتها.
  final Color textColor;

  /// حجم خط العدد داخل الدائرة.
  final double numberSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${topic.solvedCount}',
              style: GoogleFonts.cairo(
                color: textColor,
                fontSize: numberSize,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              topic.name,
              style: GoogleFonts.cairo(
                color: textColor,
                fontSize: numberSize * 0.42,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// شريط تقدم موضوع واحد أسفل كارت المسائل: الاسم والنسبة فوق
/// شريط ملوّن يمتلئ من جهة البداية (اليمين في RTL).
class _TopicBar extends StatelessWidget {
  const _TopicBar({required this.topic, required this.color});

  /// بيانات الموضوع: الاسم ونسبة الإتقان.
  final TopicProgress topic;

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
                '${topic.percent}%',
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
                  height: 12,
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
                    width: constraints.maxWidth * topic.percent / 100,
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

/// البانر الليموني أسفل الشاشة: «جلستك الجاية» ووصف المحاكاة،
/// وكبسولة بيضاء بالموعد، وزر أسود يفتح شاشة التدريب.
class _NextSessionBanner extends StatelessWidget {
  const _NextSessionBanner({required this.data});

  /// لقطة الملخّص التي يُؤخذ منها وصف الجلسة وموعدها.
  final DashboardSnapshot data;

  @override
  Widget build(BuildContext context) {
    // أضعف موضوع من بيانات المستخدم هو سبب الخطوة التالية،
    // والحساب الفارغ يرشد لأول فعل محدد بدل أرقام صفر مبهمة.
    final weakest = data.topics.isEmpty
        ? null
        : data.topics.reduce((a, b) => a.percent <= b.percent ? a : b);
    final why = data.solved == 0
        ? context.t(
            'لسه ما حللتش أول مسألة — ابدأ بمشهد بصري واحد واكتب حله، '
                'وبعدها أرقامك هنا هتتبني من تسليماتك الحقيقية.',
            'No solved problem yet — start with one visual scene and code it.',
          )
        : weakest == null
            ? data.nextSessionDescription
            : context.t(
                '${data.nextSessionDescription} — لأن أضعف موضوع عندك '
                    'دلوقتي هو ${weakest.name} بنسبة إتقان ${weakest.percent}%.',
                '${data.nextSessionDescription} — weakest topic: '
                    '${weakest.name} at ${weakest.percent}%.',
              );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t('خطوتك التالية الآن', 'Your next step now'),
          style: GoogleFonts.cairo(
            color: AppColors.onLime,
            fontSize: 26,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          why,
          style: GoogleFonts.ibmPlexSansArabic(
            color: AppColors.onLime,
            fontSize: 16,
            height: 1.6,
          ),
        ),
      ],
    );

    // كبسولة الموعد البيضاء.
    final whenPill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        data.nextSessionWhen,
        style: GoogleFonts.ibmPlexSansArabic(
          color: AppColors.ink,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    // زر بدء المحاكاة الأسود، وينقّل إلى شاشة التدريب.
    final startButton = FilledButton(
      onPressed: () => context.go(AppRoutes.problems),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(context.t('افتح مسألة اليوم', "Open today's problem")),
    );

    return BentoCard(
      color: AppColors.lime,
      padding: const EdgeInsets.all(28),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // على العرض الواسع: النص يمينًا، والموعد والزر في الطرف
          // المقابل كما في الفريم؛ وعلى الضيق يترتب الكل عموديًّا.
          if (constraints.maxWidth >= 700) {
            return Row(
              children: [
                Expanded(child: texts),
                const SizedBox(width: 20),
                whenPill,
                const SizedBox(width: 14),
                startButton,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              texts,
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [whenPill, startButton],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// شارة كبسولة صغيرة ملوّنة بنص داكن، مثل «+12%» أو «AC».
class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  /// نص الشارة.
  final String label;

  /// لون خلفية الشارة من ألوان الهوية الفاتحة.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          label,
          style: GoogleFonts.cairo(
            color: AppColors.onLime,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}


/// بطاقة الدرس التالي من مسار التعلم: أول درس لم يُكمل بعد مع
/// هدفه ونسبة إتمام مرحلته، محسوبة من تقدم المستخدم الحقيقي.
/// عند تعذر التحميل تختفي البطاقة بدل عرض بيانات تجريبية.
class _NextLessonCard extends StatefulWidget {
  const _NextLessonCard({this.repository});

  final LearningRepository? repository;

  @override
  State<_NextLessonCard> createState() => _NextLessonCardState();
}

class _NextLessonCardState extends State<_NextLessonCard> {
  LearningLesson? _next;
  int _stageDone = 0;
  int _stageTotal = 0;
  bool _allDone = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repository =
        widget.repository ?? const SupabaseLearningRepository();
    try {
      final lessons = await repository.getLessons();
      final completed = await repository.getCompletedSlugs();
      if (!mounted || lessons.isEmpty) return;
      LearningLesson? next;
      for (final lesson in lessons) {
        if (!completed.contains(lesson.slug)) {
          next = lesson;
          break;
        }
      }
      final stage = next?.stage ?? lessons.last.stage;
      final stageLessons = lessons.where((l) => l.stage == stage).toList();
      setState(() {
        _next = next;
        _allDone = next == null;
        _stageTotal = stageLessons.length;
        _stageDone =
            stageLessons.where((l) => completed.contains(l.slug)).length;
      });
    } catch (_) {
      // بلا بيانات حقيقية لا نعرض بطاقة درس تجريبية.
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = _next;
    if (next == null && !_allDone) return const SizedBox.shrink();
    final percent =
        _stageTotal == 0 ? 0 : (_stageDone * 100 / _stageTotal).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: BentoCard(
        color: AppColors.lavender,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _allDone
                        ? 'أكملت مسار التعلم كله'
                        : 'درسُك التالي في المسار: ${next!.title}',
                    style: GoogleFonts.cairo(
                      color: AppColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _allDone
                        ? 'راجع بسرعة أو ادخل مسائل ICPC مباشرة.'
                        : '${next!.goal} — أكملت $_stageDone من '
                            '$_stageTotal في هذه المرحلة ($percent%).',
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: AppColors.ink,
                      fontSize: 14.5,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            FilledButton(
              onPressed: () => context.go(
                _allDone
                    ? AppRoutes.learning
                    : '${AppRoutes.lesson}?slug=${next!.slug}',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: Colors.white,
              ),
              child: Text(_allDone ? 'خريطة المسار' : 'افتح الدرس'),
            ),
          ],
        ),
      ),
    );
  }
}
