// =============================================================================
// صفحة الهبوط (Landing) لمنصة Slovac — الصفحة التسويقية العامة
// -----------------------------------------------------------------------------
// صفحة عربية RTL طويلة قابلة للتمرير، تعرّف الزائر بالمنصة قبل إنشاء
// حساب، وأقسامها بالترتيب: الشريط العلوي، البطل (Hero) بأرقام ضخمة
// ودوائر متداخلة وSlo، شريط موضوعات أسود، مقارنة «من غير Slovac /
// مع Slovac»، أربع خطوات مع بطاقة رسم بياني سوداء، ست مميزات،
// موضوعات بأشرطة تقدّم، شريط إحصائيات ليموني، قسم المدرب والفريق،
// الأسئلة الشائعة، بطاقة دعوة أخيرة سوداء، ثم التذييل.
//
// التجاوب مع الشاشات: العرض 900 فأكثر يُعامل كشاشة واسعة (صفوف
// جنبًا إلى جنب وأعمدة أكثر)، وأقل من 640 كجوال (عمود واحد وحشوة
// وأحجام خط أصغر، ويناسب عرض 390)، وبينهما تخطيط متوسط. المحتوى
// نفسه لا يتغيّر؛ تتغيّر فقط طريقة ترتيبه وعدد الأعمدة.
// =============================================================================

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/bento_card.dart';
import 'package:slovac/core/widgets/buttons.dart';
import 'package:slovac/core/widgets/pill_badge.dart';
import 'package:slovac/core/widgets/slo_mascot.dart';
import 'package:slovac/core/widgets/slovac_logo.dart';

/// صفحة الهبوط العامة لمنصة Slovac.
///
/// الصفحة عربية وRTL بالكامل (الاتجاه مضبوط من جذر التطبيق)، والأرقام
/// والمصطلحات الإنجليزية محطوطة داخل جزر LTR صريحة عشان ما تتلخبطش.
class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    // نقاط التحوّل المتجاوبة: واسعة من 900، وجوال أقل من 640،
    // ومتوسطة بينهما. تُحسب مرة هنا وتُمرَّر للأقسام التي تحتاجها.
    final double width = MediaQuery.sizeOf(context).width;
    final bool isWide = width >= 900;
    final bool isMobile = width < 640;
    // حشوة جانبية أصغر على الجوال لاستغلال العرض الضيق، وعرض المحتوى
    // الفعلي بعد خصمها؛ يُستخدم لحساب عرض بطاقات الشبكات (Wrap) حتى
    // تتوزع الأعمدة بدقة دون فيض أو فراغات زائدة.
    final double pagePadding = isMobile ? 16 : 28;
    final double contentWidth =
        math.min(width, 1240.0) - (pagePadding * 2);

    // الصفحة كلها قائمة واحدة قابلة للتمرير، والمحتوى محصور بعرض
    // أقصى 1240 في المنتصف حتى لا يتمدد على الشاشات فائقة الاتساع.
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: pagePadding,
            vertical: isMobile ? 14 : 22,
          ),
          children: <Widget>[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // 1) الشريط العلوي: الشعار وروابط التنقّل وزرّا الدخول.
                    _TopBar(isWide: isWide, isMobile: isMobile),
                    SizedBox(height: isMobile ? 18 : 28),
                    // 2) البطل: العنوان الرئيسي وأزرار البدء والتكوين البصري.
                    _Hero(isWide: isWide, isMobile: isMobile),
                    const SizedBox(height: 20),
                    // 3) شريط الموضوعات الأسود أسفل البطل مباشرة.
                    const _TopicsStrip(),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 4) مقارنة «من غير Slovac / مع Slovac».
                    _WhySlovac(isWide: isWide),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 5) أربع خطوات للشرح البصري وبطاقة الرسم البياني.
                    _HowItWorks(
                      isWide: isWide,
                      isMobile: isMobile,
                      contentWidth: contentWidth,
                    ),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 6) المميزات الست في شبكة بطاقات.
                    _Features(
                      isWide: isWide,
                      isMobile: isMobile,
                      contentWidth: contentWidth,
                    ),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 7) الموضوعات والمستويات مع أشرطة التقدّم.
                    _TopicsAndLevels(
                      isWide: isWide,
                      contentWidth: contentWidth,
                    ),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 8) شريط الإحصائيات الليموني بأرقام ضخمة.
                    const _StatsStrip(),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 9) قسم المدرب والفريق وتقدّم الأعضاء.
                    _CoachAndTeam(isWide: isWide),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 10) الأسئلة الشائعة القابلة للطي والفتح.
                    const _Faq(),
                    SizedBox(height: isMobile ? 44 : 72),
                    // 11) بطاقة الدعوة الأخيرة السوداء لإنشاء حساب.
                    _FinalCta(isWide: isWide, isMobile: isMobile),
                    SizedBox(height: isMobile ? 36 : 52),
                    // 12) التذييل: الشعار وروابط سريعة وسطر ختامي.
                    const _Footer(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// أدوات تنسيق مشتركة
// ---------------------------------------------------------------------------

/// نمط عناوين موحّد مبني على خط العناوين في الثيم (Cairo)، مع
/// التحكم في الحجم واللون وارتفاع السطر عند كل استخدام.
TextStyle _heading(
  BuildContext context, {
  required double size,
  Color? color,
  double height = 1.15,
}) {
  final TextTheme textTheme = Theme.of(context).textTheme;
  final TextStyle base = textTheme.displayMedium ?? const TextStyle();
  return base.copyWith(
    fontSize: size,
    fontWeight: FontWeight.w800,
    height: height,
    color: color ?? context.text,
  );
}

/// نمط نصوص الشرح الموحّد، بلون ثانوي افتراضيًا وارتفاع سطر مريح
/// للقراءة العربية الطويلة.
TextStyle _body(
  BuildContext context, {
  double size = 16,
  Color? color,
  FontWeight weight = FontWeight.w400,
  double height = 1.7,
}) {
  final TextTheme textTheme = Theme.of(context).textTheme;
  final TextStyle base = textTheme.bodyLarge ?? const TextStyle();
  return base.copyWith(
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color ?? context.subText,
  );
}

/// ترويسة كل قسم: شارة صغيرة، ثم عنوان كبير، ثم سطر شرح، بمسافات
/// وأحجام تصغر تلقائيًا على الجوال.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.badge,
    required this.title,
    required this.subtitle,
    this.badgeColor,
  });

  final String badge;
  final String title;
  final String subtitle;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 640;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        PillBadge(label: badge, color: badgeColor),
        const SizedBox(height: 16),
        Text(
          title,
          style: _heading(context, size: isMobile ? 32 : 44),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(subtitle, style: _body(context, size: 17)),
        ),
        SizedBox(height: isMobile ? 24 : 34),
      ],
    );
  }
}

/// صف على الشاشات الواسعة وعمود على الضيقة، بمسافة موحّدة بين العناصر.
class _ResponsiveRow extends StatelessWidget {
  const _ResponsiveRow({
    required this.isWide,
    required this.children,
    this.gap = 20,
  });

  final bool isWide;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            children[i],
            if (i != children.length - 1) SizedBox(height: gap),
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = 0; i < children.length; i++) ...<Widget>[
          Expanded(child: children[i]),
          if (i != children.length - 1) SizedBox(width: gap),
        ],
      ],
    );
  }
}

/// شريط تقدّم سميك مدوّر الأطراف بلون قابل للتخصيص، يُستخدم في
/// بطاقات الموضوعات وصفوف أعضاء الفريق.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.value,
    required this.color,
    this.height = 12,
  });

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value,
        minHeight: height,
        backgroundColor: context.isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.08),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1) الشريط العلوي
// ---------------------------------------------------------------------------

/// الشريط العلوي: الشعار دائمًا، وروابط الأقسام تظهر على الشاشات
/// الواسعة فقط، بينما يبقى زرّا «دخول» و«اعمل حساب» في كل الأحجام.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SlovacLogo(size: isMobile ? 34 : 42, withWordmark: true),
        const Spacer(),
        // على الشاشات الواسعة: روابط أقسام وزر دخول بإطار؛ وعلى
        // الضيقة نكتفي برابط «دخول» نصي حتى لا يزدحم الشريط.
        if (isWide) ...<Widget>[
          _NavLink(label: 'إزاي بيشتغل', onTap: () {}),
          _NavLink(label: 'المميزات', onTap: () {}),
          _NavLink(label: 'الموضوعات', onTap: () {}),
          _NavLink(label: 'الأسئلة', onTap: () {}),
          const SizedBox(width: 18),
          SecondaryButton(
            label: 'دخول',
            onPressed: () => context.go(AppRoutes.signIn),
          ),
          const SizedBox(width: 10),
        ] else ...<Widget>[
          TextButton(
            onPressed: () => context.go(AppRoutes.signIn),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'دخول',
              style: _body(
                context,
                size: 15,
                weight: FontWeight.w700,
                color: context.text,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        PrimaryButton(
          label: 'اعمل حساب',
          onPressed: () => context.go(AppRoutes.createAccount),
        ),
      ],
    );
  }
}

/// رابط تنقّل نصي بسيط، يُستخدم في الشريط العلوي والتذييل معًا.
class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: _body(
          context,
          size: 15,
          weight: FontWeight.w600,
          color: context.text,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2) البطل (Hero)
// ---------------------------------------------------------------------------

/// قسم البطل: نص تسويقي وأزرار بدء وإحصائيات صغيرة في جهة، وتكوين
/// بصري بدوائر متداخلة وSlo في الجهة الأخرى؛ جنبًا إلى جنب على
/// الشاشات الواسعة، ومكدّسًا عموديًا على الضيقة والجوال.
class _Hero extends StatelessWidget {
  const _Hero({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    // جهة النص: شارة، وعنوان ضخم تُظلَّل كلماته الأخيرة بالليموني،
    // وشرح قصير، ثم أزرار إنشاء الحساب ومشاهدة شرح بصري وتشغيل
    // شاشة البداية، وأخيرًا أرقام سريعة عن المنصة.
    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const PillBadge(label: 'منصة تدريب ICPC بالعربي'),
        const SizedBox(height: 22),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              const TextSpan(text: 'افهم المسألة.\nشوفها بتتحرك.\n'),
              TextSpan(
                text: 'حلّها أسرع.',
                style: TextStyle(
                  color: AppColors.onLime,
                  backgroundColor: AppColors.lime,
                ),
              ),
            ],
          ),
          style: _heading(
            context,
            size: isMobile ? 40 : (isWide ? 64 : 52),
            height: 1.25,
          ),
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Text(
            'Slovac بيحوّل مسائل البرمجة التنافسية لشرح بصري خطوة بخطوة: '
            'تفهم المطلوب، تشوف الخوارزمية وهي شغّالة، وتقارن نفسك بشبح '
            'حلّك السابق لحد ما تبقى أسرع في كل مرة.',
            style: _body(context, size: isMobile ? 16 : 18),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            PrimaryButton(
              label: 'اعمل حساب وابدأ مجانًا',
              icon: Icons.arrow_back,
              onPressed: () => context.go(AppRoutes.createAccount),
            ),
            SecondaryButton(
              label: 'شوف شرح بصري',
              icon: Icons.play_circle_outline,
              onPressed: () => context.go(AppRoutes.problems),
            ),
            TextButton.icon(
              onPressed: () => context.go(AppRoutes.splash),
              icon: Icon(
                Icons.auto_awesome_outlined,
                size: 19,
                color: context.text,
              ),
              label: Text(
                'شغّل السبلاش',
                style: _body(
                  context,
                  size: 15,
                  weight: FontWeight.w700,
                  color: context.text,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: isMobile ? 32 : 44),
        const _HeroStats(),
      ],
    );

    const Widget visual = _HeroVisual();

    // التبديل المتجاوب للبطل: صف بنسب 6:5 على الواسعة، وعمود يضع
    // التكوين البصري تحت النص على الضيقة.
    return BentoCard(
      padding: EdgeInsets.all(isMobile ? 22 : 40),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(flex: 6, child: copy),
                const SizedBox(width: 36),
                const Expanded(flex: 5, child: visual),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                copy,
                const SizedBox(height: 32),
                visual,
              ],
            ),
    );
  }
}

/// صف الأرقام السريعة أسفل نص البطل؛ Wrap يلفّها عند ضيق العرض.
class _HeroStats extends StatelessWidget {
  const _HeroStats();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 28,
      runSpacing: 20,
      children: <Widget>[
        _HeroStat(value: '16', label: 'شاشة كاملة'),
        _HeroStat(value: '4', label: 'خطوات شرح بصري'),
        _HeroStat(value: '4', label: 'لغات برمجة'),
        _HeroStat(value: '4', label: 'تلميحات متدرجة'),
      ],
    );
  }
}

/// رقم ضخم واحد مع خط ليموني صغير تحته ووصف قصير.
class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 640;
    return SizedBox(
      width: isMobile ? 128 : 132,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: _heading(context, size: isMobile ? 44 : 54, height: 1),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 34,
            height: 6,
            decoration: BoxDecoration(
              color: AppColors.lime,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: _body(context, size: 14, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// التكوين البصري في البطل: دوائر متداخلة وبطاقات نتيجة وشبح Slo.
class _HeroVisual extends StatelessWidget {
  const _HeroVisual();

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 640;
    final double height = isMobile ? 360 : 440;
    // عرض التصميم الذي رُتّبت عليه العناصر بمواضع ثابتة؛ على عرض
    // أضيق يُقاس التكوين كله بمعامل واحد حتى لا تُقصّ الدوائر أو
    // تتغطى البطاقات.
    final double designWidth = isMobile ? 380 : 540;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double scale = (constraints.maxWidth / designWidth)
            .clamp(0.5, 1.0)
            .toDouble();
        return SizedBox(
          height: height * scale,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: designWidth,
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
        children: <Widget>[
          // دائرة لافندر كبيرة في الخلفية.
          PositionedDirectional(
            top: 8,
            end: 6,
            child: Container(
              width: isMobile ? 190 : 240,
              height: isMobile ? 190 : 240,
              decoration: const BoxDecoration(
                color: AppColors.lavender,
                shape: BoxShape.circle,
              ),
            ),
          ),
          // دائرة لايم متداخلة معاها.
          PositionedDirectional(
            bottom: 18,
            start: 0,
            child: Container(
              width: isMobile ? 170 : 215,
              height: isMobile ? 170 : 215,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Slo في النص.
          Align(
            alignment: Alignment.center,
            child: SloMascot(size: isMobile ? 150 : 190),
          ),
          // دائرة سوداء: تقييم Dijkstra.
          PositionedDirectional(
            top: 0,
            start: isMobile ? 2 : 18,
            child: Container(
              width: isMobile ? 118 : 142,
              height: isMobile ? 118 : 142,
              decoration: const BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '1500',
                      style: _heading(
                        context,
                        size: isMobile ? 34 : 42,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'Dijkstra',
                      style: TextStyle(
                        color: AppColors.lime,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // بطاقة نتيجة الحل.
          PositionedDirectional(
            bottom: isMobile ? 6 : 22,
            end: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: context.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: context.isDark
                      ? Colors.white.withValues(alpha: 0.14)
                      : Colors.black.withValues(alpha: 0.08),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.10),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.lime,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'الحل اتقبل',
                        style: _body(
                          context,
                          size: 14,
                          weight: FontWeight.w700,
                          color: context.text,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      'AC · 0.42s · 12MB',
                      style: _heading(context, size: 19, height: 1.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // شارة سباق الشبح.
          PositionedDirectional(
            top: isMobile ? 128 : 158,
            end: isMobile ? 0 : 8,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(
                    Icons.timer_outlined,
                    size: 17,
                    color: AppColors.lime,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '-9 دقايق قدام الشبح',
                    style: _body(
                      context,
                      size: 13,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 3) شريط الموضوعات الأسود
// ---------------------------------------------------------------------------

/// شريط أسود يعرض أسماء الموضوعات الإنجليزية مفصولة بنقاط ليمونية
/// ولافندر بالتناوب، وباتجاه LTR لأن الأسماء إنجليزية.
class _TopicsStrip extends StatelessWidget {
  const _TopicsStrip();

  static const List<String> _topics = <String>[
    'Strings',
    'Number Theory',
    'Segment Tree',
    'Binary Search',
    'Greedy',
    'Graphs',
    'DP',
    'Dijkstra',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 18,
          runSpacing: 14,
          children: <Widget>[
            for (int i = 0; i < _topics.length; i++) ...<Widget>[
              Text(
                _topics[i],
                style: _heading(context, size: 19, color: Colors.white),
              ),
              if (i != _topics.length - 1)
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: i.isEven ? AppColors.lime : AppColors.lavender,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4) ليه Slovac؟ من غيره / معاه
// ---------------------------------------------------------------------------

/// قسم المقارنة: بطاقة فاتحة لمعاناة التدريب من غير المنصة، وبطاقة
/// سوداء لما تقدّمه Slovac؛ جنبًا إلى جنب واسعًا ومكدّستين ضيّقًا.
class _WhySlovac extends StatelessWidget {
  const _WhySlovac({required this.isWide});

  final bool isWide;

  static const List<String> _without = <String>[
    'تقرأ المسألة ثلاث مرات ولسه مش متأكد المطلوب إيه بالظبط.',
    'تفتح Editorial إنجليزي طويل وتضيع في نص الطريق.',
    'تكتب حل وتجرّب، ولو طلع WA مش عارف الغلطة فين.',
    'تتدرّب عشوائي من غير ما تعرف نقطة ضعفك الحقيقية.',
  ];

  static const List<String> _with = <String>[
    'المسألة بتتشرح بصريًا خطوة خطوة قبل ما تكتب سطر كود.',
    'تشوف الخوارزمية وهي بتتحرك على مثال حقيقي قدام عينك.',
    'تلميحات متدرجة توصّلك للحل من غير ما تحرق الفكرة كلها.',
    'تحليل أداء وخطة تدريب مبنية على مستواك الفعلي.',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _SectionHeader(
          badge: 'ليه Slovac؟',
          title: 'الفرق بين التخمين والفهم',
          subtitle:
              'أغلب وقت المسابقة بيضيع قبل ما تكتب الكود أصلًا: في فهم '
              'المسألة واختيار الطريقة. Slovac بيختصر الجزء ده.',
        ),
        _ResponsiveRow(
          isWide: isWide,
          children: <Widget>[
            _ComparisonCard(
              title: 'من غير Slovac',
              items: _without,
              icon: Icons.close_rounded,
              iconColor: context.subText,
              dark: false,
            ),
            _ComparisonCard(
              title: 'مع Slovac',
              items: _with,
              icon: Icons.check_rounded,
              iconColor: AppColors.lime,
              dark: true,
            ),
          ],
        ),
      ],
    );
  }
}

/// بطاقة مقارنة واحدة (فاتحة أو سوداء) بقائمة نقاط وأيقونات صح/خطأ.
class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({
    required this.title,
    required this.items,
    required this.icon,
    required this.iconColor,
    required this.dark,
  });

  final String title;
  final List<String> items;
  final IconData icon;
  final Color iconColor;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color titleColor = dark ? Colors.white : context.text;
    final Color itemColor = dark
        ? Colors.white.withValues(alpha: 0.82)
        : context.subText;

    return BentoCard(
      color: dark ? AppColors.ink : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: dark
                      ? AppColors.lime
                      : (context.isDark
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.black.withValues(alpha: 0.06)),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: dark ? AppColors.onLime : context.subText,
                ),
              ),
              const SizedBox(width: 14),
              Text(title, style: _heading(context, size: 26, color: titleColor)),
            ],
          ),
          const SizedBox(height: 24),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    items[i],
                    style: _body(context, size: 16, color: itemColor),
                  ),
                ),
              ],
            ),
            if (i != items.length - 1) const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5) إزاي بيشتغل: 4 خطوات + عرض بصري
// ---------------------------------------------------------------------------

/// بيانات خطوة واحدة من خطوات الشرح البصري الأربع: رقمها وعنوانها
/// ونصها ولون التمييز الخاص بها.
class _Step {
  const _Step({
    required this.number,
    required this.title,
    required this.text,
    required this.accent,
  });

  final String number;
  final String title;
  final String text;
  final Color accent;
}

/// قسم «إزاي بيشتغل»: أربع بطاقات خطوات ثم بطاقة الرسم البياني
/// السوداء. عدد الأعمدة 4 على الواسعة و2 على المتوسطة و1 على الجوال.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks({
    required this.isWide,
    required this.isMobile,
    required this.contentWidth,
  });

  final bool isWide;
  final bool isMobile;
  final double contentWidth;

  static const List<_Step> _steps = <_Step>[
    _Step(
      number: '01',
      title: 'معنى المسألة',
      text:
          'بنعيد صياغة المسألة بالعربي وبمثال صغير، لحد ما المطلوب '
          'يبقى واضح تمامًا قبل أي كود.',
      accent: AppColors.lime,
    ),
    _Step(
      number: '02',
      title: 'تحويلها لموديل',
      text:
          'نشوف المسألة على حقيقتها: جراف، مصفوفة، أو حالات DP، '
          'وإيه اللي بيتغيّر مع كل خطوة.',
      accent: AppColors.lavender,
    ),
    _Step(
      number: '03',
      title: 'ليه الطريقة دي',
      text:
          'ليه Dijkstra هنا ومش BFS؟ بنقارن البدائل ونفهم سبب '
          'الاختيار، مش بس نحفظ الحل.',
      accent: AppColors.lime,
    ),
    _Step(
      number: '04',
      title: 'التنفيذ',
      text:
          'تكتب الحل في مساحة الكود، تجرّبه على حالات جاهزة، '
          'وتسلّم وانت واثق من النتيجة.',
      accent: AppColors.lavender,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // حساب عرض كل بطاقة من عرض المحتوى الفعلي بعد خصم الفجوات، حتى
    // تملأ الشبكة العرض المتاح تمامًا في كل حجم شاشة.
    final int columns = isWide ? 4 : (isMobile ? 1 : 2);
    final double cardWidth =
        (contentWidth - (20 * (columns - 1))) / columns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _SectionHeader(
          badge: 'إزاي بيشتغل',
          title: 'أربع خطوات من القراءة للقبول',
          subtitle:
              'كل مسألة في Slovac ماشية بنفس الرحلة: افهم، حوّل لموديل، '
              'برّر الطريقة، وبعدين نفّذ. كده المهارة بتثبت ومش بتتنسي.',
          badgeColor: AppColors.lavender,
        ),
        Wrap(
          spacing: 20,
          runSpacing: 20,
          children: <Widget>[
            for (final _Step step in _steps)
              SizedBox(
                width: cardWidth,
                child: _StepCard(step: step),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _GraphDemo(isWide: isWide, isMobile: isMobile),
      ],
    );
  }
}

/// بطاقة خطوة واحدة: رقم ضخم وخط ملوّن وعنوان وشرح قصير.
class _StepCard extends StatelessWidget {
  const _StepCard({required this.step});

  final _Step step;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              step.number,
              style: _heading(context, size: 56, height: 1),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: 40,
            height: 7,
            decoration: BoxDecoration(
              color: step.accent,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
          const SizedBox(height: 16),
          Text(step.title, style: _heading(context, size: 23)),
          const SizedBox(height: 8),
          Text(step.text, style: _body(context, size: 15)),
        ],
      ),
    );
  }
}

/// بطاقة سوداء فيها رسم جراف صغير كمثال على الشرح البصري.
class _GraphDemo extends StatelessWidget {
  const _GraphDemo({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const PillBadge(label: 'شرح بصري حي'),
        const SizedBox(height: 18),
        Text(
          'شوف أقصر طريق وهو بيتبني',
          style: _heading(context, size: isMobile ? 28 : 36, color: Colors.white),
        ),
        const SizedBox(height: 12),
        Text(
          'في مسألة Dijkstra، كل عقدة بتتلوّن أول ما يتثبّت أقصر طريق '
          'ليها، والحافة اللي اخترناها بتلمع باللايم. بتتحكم في السرعة، '
          'ترجع خطوة، وتشوف ليه الطريق ده كسب غيره.',
          style: _body(
            context,
            size: 16,
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: const <Widget>[
            _LegendDot(color: AppColors.lime, label: 'الطريق الأقصر'),
            _LegendDot(color: AppColors.lavender, label: 'عقدة اتثبّتت'),
            _LegendDot(color: Colors.white, label: 'لسه بنستكشفها'),
          ],
        ),
      ],
    );

    final Widget graph = Container(
      height: isMobile ? 240 : 300,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: const CustomPaint(
        painter: _GraphPainter(),
        size: Size.infinite,
      ),
    );

    return BentoCard(
      color: AppColors.ink,
      padding: EdgeInsets.all(isMobile ? 24 : 36),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(flex: 5, child: copy),
                const SizedBox(width: 36),
                Expanded(flex: 6, child: graph),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                copy,
                const SizedBox(height: 26),
                graph,
              ],
            ),
    );
  }
}

/// عنصر في مفتاح ألوان الرسم البياني: نقطة ملوّنة واسم معناها.
class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: _body(
            context,
            size: 13,
            weight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

/// رسّام الرسم البياني التوضيحي (Dijkstra) داخل البطاقة السوداء:
/// عقد وحواف ثابتة تُرسم برمجيًا، مع تظليل أقصر طريق بالليموني.
/// الرسم ثابت لا يتحرّك، ومواضع العقد نسب من حجم البطاقة فيتجاوب
/// مع أي عرض دون تشويه.
class _GraphPainter extends CustomPainter {
  const _GraphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // مواضع العقد كنسب من حجم البطاقة عشان الرسم يبقى متجاوب.
    final List<Offset> nodes = <Offset>[
      Offset(size.width * 0.10, size.height * 0.55),
      Offset(size.width * 0.32, size.height * 0.22),
      Offset(size.width * 0.34, size.height * 0.82),
      Offset(size.width * 0.58, size.height * 0.48),
      Offset(size.width * 0.72, size.height * 0.16),
      Offset(size.width * 0.90, size.height * 0.62),
    ];

    const List<List<int>> edges = <List<int>>[
      <int>[0, 1],
      <int>[0, 2],
      <int>[1, 3],
      <int>[2, 3],
      <int>[1, 4],
      <int>[3, 4],
      <int>[3, 5],
      <int>[4, 5],
    ];

    // الحواف العادية.
    final Paint edgePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final List<int> edge in edges) {
      canvas.drawLine(nodes[edge[0]], nodes[edge[1]], edgePaint);
    }

    // أقصر طريق مظلّل باللايم: 0 → 1 → 3 → 5.
    final Paint pathPaint = Paint()
      ..color = AppColors.lime
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    const List<int> shortestPath = <int>[0, 1, 3, 5];
    for (int i = 0; i < shortestPath.length - 1; i++) {
      canvas.drawLine(
        nodes[shortestPath[i]],
        nodes[shortestPath[i + 1]],
        pathPaint,
      );
    }

    // العقد: البداية والنهاية لايم، اللي اتثبّتت لافندر، والباقي أبيض.
    const List<Color> nodeColors = <Color>[
      AppColors.lime,
      AppColors.lavender,
      Colors.white,
      AppColors.lavender,
      Colors.white,
      AppColors.lime,
    ];
    const List<String> labels = <String>['0', '4', '7', '9', '12', '15'];

    for (int i = 0; i < nodes.length; i++) {
      final bool isEndpoint = i == 0 || i == nodes.length - 1;
      final double radius = isEndpoint ? 27 : 23;
      canvas.drawCircle(
        nodes[i],
        radius,
        Paint()..color = nodeColors[i],
      );
      canvas.drawCircle(
        nodes[i],
        radius,
        Paint()
          ..color = AppColors.panel
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

      final TextPainter textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            color: AppColors.onLime,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        nodes[i] - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  @override
  // لا حاجة لإعادة الرسم أبدًا لأن الشكل ثابت لا يعتمد على أي حالة.
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// 6) المميزات
// ---------------------------------------------------------------------------

/// بيانات ميزة واحدة: أيقونتها وعنوانها ونصها ولونها، وهل بطاقتها
/// سوداء مميّزة أم بيضاء عادية.
class _Feature {
  const _Feature({
    required this.icon,
    required this.title,
    required this.text,
    required this.accent,
    required this.dark,
  });

  final IconData icon;
  final String title;
  final String text;
  final Color accent;
  final bool dark;
}

/// قسم المميزات الست في شبكة: 3 أعمدة على الواسعة و2 على المتوسطة
/// وعمود واحد على الجوال، وبطاقة «سباق الشبح» سوداء لتبرز بينها.
class _Features extends StatelessWidget {
  const _Features({
    required this.isWide,
    required this.isMobile,
    required this.contentWidth,
  });

  final bool isWide;
  final bool isMobile;
  final double contentWidth;

  static const List<_Feature> _features = <_Feature>[
    _Feature(
      icon: Icons.visibility_outlined,
      title: 'شرح بصري',
      text:
          'كل خوارزمية بتتحرك قدامك خطوة بخطوة على مثال حقيقي، '
          'مع تحكم كامل في السرعة والرجوع لأي خطوة.',
      accent: AppColors.lime,
      dark: false,
    ),
    _Feature(
      icon: Icons.insights_outlined,
      title: 'تحليل أداء',
      text:
          'بنقيس وقتك ودقتك لكل موضوع، ونطلع لك خريطة واضحة '
          'بنقاط قوتك واللي محتاج شغل عليه.',
      accent: AppColors.lavender,
      dark: false,
    ),
    _Feature(
      icon: Icons.sports_esports_outlined,
      title: 'سباق الشبح',
      text:
          'سابق نفسك: شبح محاولتك السابقة بيحل معاك في نفس الوقت، '
          'وشوف انت متقدم عنه بكام دقيقة.',
      accent: AppColors.lime,
      dark: true,
    ),
    _Feature(
      icon: Icons.route_outlined,
      title: 'خطة تدريب',
      text:
          'مسار متدرج من الأساسيات للموضوعات المتقدمة، بمسائل '
          'مختارة على قد مستواك الحالي بالظبط.',
      accent: AppColors.lavender,
      dark: false,
    ),
    _Feature(
      icon: Icons.code_outlined,
      title: 'مساحة كود',
      text:
          'محرر سريع بأربع لغات، حالات اختبار جاهزة، وتشغيل فوري '
          'من غير ما تخرج من الصفحة.',
      accent: AppColors.lime,
      dark: false,
    ),
    _Feature(
      icon: Icons.groups_outlined,
      title: 'للفريق والكوتش',
      text:
          'الكوتش بيتابع تقدم الفريق كله من شاشة واحدة، وبيوزّع '
          'التدريبات حسب مستوى كل عضو.',
      accent: AppColors.lavender,
      dark: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final int columns = isWide ? 3 : (isMobile ? 1 : 2);
    final double cardWidth =
        (contentWidth - (20 * (columns - 1))) / columns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _SectionHeader(
          badge: 'المميزات',
          title: 'كل اللي تحتاجه عشان تتقدّم',
          subtitle:
              'من أول قراءة المسألة لحد تحليل أدائك بعد التسليم، '
              'الأدوات كلها في مكان واحد وبالعربي.',
        ),
        Wrap(
          spacing: 20,
          runSpacing: 20,
          children: <Widget>[
            for (final _Feature feature in _features)
              SizedBox(
                width: cardWidth,
                child: _FeatureCard(feature: feature),
              ),
          ],
        ),
      ],
    );
  }
}

/// بطاقة ميزة واحدة: أيقونة داخل مربع ملوّن مدوّر، وعنوان، وشرح.
class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.feature});

  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    final Color titleColor = feature.dark ? Colors.white : context.text;
    final Color textColor = feature.dark
        ? Colors.white.withValues(alpha: 0.78)
        : context.subText;

    return BentoCard(
      color: feature.dark ? AppColors.ink : null,
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: feature.accent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              feature.icon,
              size: 28,
              color: AppColors.onLime,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            feature.title,
            style: _heading(context, size: 24, color: titleColor),
          ),
          const SizedBox(height: 8),
          Text(feature.text, style: _body(context, size: 15, color: textColor)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 7) الموضوعات والمستويات
// ---------------------------------------------------------------------------

/// بيانات موضوع تدريبي: اسمه الإنجليزي ومستواه ونسبة تقدّمه وعدد
/// المسائل المحلولة ولون شريطه.
class _Topic {
  const _Topic({
    required this.name,
    required this.level,
    required this.progress,
    required this.solved,
    required this.accent,
  });

  final String name;
  final String level;
  final double progress;
  final String solved;
  final Color accent;
}

/// قسم الموضوعات والمستويات: بطاقات بشريط تقدّم لكل موضوع، في
/// عمودين على الشاشات الواسعة وعمود واحد فيما دونها.
class _TopicsAndLevels extends StatelessWidget {
  const _TopicsAndLevels({
    required this.isWide,
    required this.contentWidth,
  });

  final bool isWide;
  final double contentWidth;

  static const List<_Topic> _topics = <_Topic>[
    _Topic(
      name: 'Dynamic Programming',
      level: 'متوسط',
      progress: 0.72,
      solved: '36 / 50 مسألة',
      accent: AppColors.lime,
    ),
    _Topic(
      name: 'Graphs',
      level: 'متوسط',
      progress: 0.58,
      solved: '29 / 50 مسألة',
      accent: AppColors.lavender,
    ),
    _Topic(
      name: 'Greedy',
      level: 'مبتدئ',
      progress: 0.84,
      solved: '42 / 50 مسألة',
      accent: AppColors.lime,
    ),
    _Topic(
      name: 'Strings',
      level: 'مبتدئ',
      progress: 0.46,
      solved: '23 / 50 مسألة',
      accent: AppColors.lavender,
    ),
    _Topic(
      name: 'Binary Search',
      level: 'مبتدئ',
      progress: 0.91,
      solved: '45 / 50 مسألة',
      accent: AppColors.lime,
    ),
    _Topic(
      name: 'Segment Tree',
      level: 'متقدم',
      progress: 0.31,
      solved: '15 / 50 مسألة',
      accent: AppColors.lavender,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final int columns = isWide ? 2 : 1;
    final double cardWidth =
        (contentWidth - (20 * (columns - 1))) / columns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _SectionHeader(
          badge: 'الموضوعات والمستويات',
          title: 'اعرف انت واقف فين بالظبط',
          subtitle:
              'كل موضوع له مستويات متدرجة وشريط تقدم بيتحرك مع كل '
              'مسألة تحلها، عشان دايمًا تعرف الخطوة الجاية.',
          badgeColor: AppColors.lavender,
        ),
        Wrap(
          spacing: 20,
          runSpacing: 20,
          children: <Widget>[
            for (final _Topic topic in _topics)
              SizedBox(
                width: cardWidth,
                child: _TopicCard(topic: topic),
              ),
          ],
        ),
      ],
    );
  }
}

/// بطاقة موضوع واحد: الاسم وشارة المستوى وشريط التقدّم، وتحته عدد
/// المسائل المحلولة والنسبة المئوية.
class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.topic});

  final _Topic topic;

  @override
  Widget build(BuildContext context) {
    final int percent = (topic.progress * 100).round();

    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    topic.name,
                    textAlign: TextAlign.left,
                    style: _heading(context, size: 21),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              PillBadge(label: topic.level, color: topic.accent),
            ],
          ),
          const SizedBox(height: 18),
          _ProgressBar(value: topic.progress, color: topic.accent, height: 14),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Text(
                topic.solved,
                style: _body(context, size: 14, weight: FontWeight.w600),
              ),
              const Spacer(),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '$percent%',
                  style: _heading(context, size: 20, height: 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 8) شريط إحصائيات لايم
// ---------------------------------------------------------------------------

/// شريط إحصائيات ليموني بأربعة أرقام ضخمة؛ Wrap يعيد توزيعها على
/// سطرين أو أكثر عند ضيق الشاشة بدل تصغيرها بشكل غير مقروء.
class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 640;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 40,
        vertical: isMobile ? 30 : 40,
      ),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 32,
        runSpacing: 28,
        children: const <Widget>[
          _BigStat(value: '16', label: 'شاشة متكاملة في المنصة'),
          _BigStat(value: '300+', label: 'مسألة بشرح بصري'),
          _BigStat(value: '8', label: 'موضوعات أساسية للمسابقات'),
          _BigStat(value: '4', label: 'لغات: C++ وPython وJava وJS'),
        ],
      ),
    );
  }
}

/// إحصائية واحدة: رقم ضخم جدًا وتحته وصف قصير بلون داكن على الليموني.
class _BigStat extends StatelessWidget {
  const _BigStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.sizeOf(context).width < 640;
    return SizedBox(
      width: isMobile ? 128 : 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: _heading(
                context,
                size: isMobile ? 52 : 72,
                color: AppColors.onLime,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: _body(
              context,
              size: 15,
              weight: FontWeight.w700,
              color: AppColors.onLime.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 9) للكوتش والفريق
// ---------------------------------------------------------------------------

/// بيانات عضو فريق في العرض التوضيحي: حرفه الأول واسمه وموضوع تركيزه
/// ونسبة تقدّمه ولون شريطه.
class _Member {
  const _Member({
    required this.initials,
    required this.name,
    required this.focus,
    required this.progress,
    required this.accent,
  });

  final String initials;
  final String name;
  final String focus;
  final double progress;
  final Color accent;
}

/// قسم المدرب والفريق: نص يشرح المتابعة وخصوصية الكود، وبطاقة
/// تقدّم الأعضاء؛ جنبًا إلى جنب واسعًا ومكدّسين ضيّقًا.
class _CoachAndTeam extends StatelessWidget {
  const _CoachAndTeam({required this.isWide});

  final bool isWide;

  static const List<_Member> _members = <_Member>[
    _Member(
      initials: 'ص',
      name: 'صهيب',
      focus: 'بيركّز على Graphs',
      progress: 0.82,
      accent: AppColors.lime,
    ),
    _Member(
      initials: 'ع',
      name: 'عبد الباقي',
      focus: 'بيركّز على DP',
      progress: 0.67,
      accent: AppColors.lavender,
    ),
    _Member(
      initials: 'م',
      name: 'ميرون',
      focus: 'بيركّز على Strings',
      progress: 0.74,
      accent: AppColors.lime,
    ),
    _Member(
      initials: 'ح',
      name: 'حنين',
      focus: 'بتركّز على Greedy',
      progress: 0.59,
      accent: AppColors.lavender,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const PillBadge(label: 'للكوتش والفريق'),
        const SizedBox(height: 18),
        Text(
          'تابع فريقك من غير ما تعطّله',
          style: _heading(
            context,
            size: MediaQuery.sizeOf(context).width < 640 ? 32 : 42,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'الكوتش بيشوف تقدم كل عضو، الموضوعات اللي واقف عندها، '
          'وآخر نشاط له، فيقدر يوجّه التدريب صح ويوزّع المهام '
          'حسب قوة كل واحد في الفريق.',
          style: _body(context, size: 17),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.lavender.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.lock_outline_rounded,
                size: 22,
                color: context.text,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'الكوتش مش بيشوف كودك قبل التسليم. الخصوصية محفوظة، '
                  'والمتابعة على التقدم والنتيجة بس.',
                  style: _body(
                    context,
                    size: 15,
                    weight: FontWeight.w600,
                    color: context.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final Widget membersCard = BentoCard(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('تقدم الفريق', style: _heading(context, size: 22)),
              const Spacer(),
              const PillBadge(label: 'الأسبوع ده'),
            ],
          ),
          const SizedBox(height: 22),
          for (int i = 0; i < _members.length; i++) ...<Widget>[
            _MemberRow(member: _members[i]),
            if (i != _members.length - 1) const SizedBox(height: 20),
          ],
        ],
      ),
    );

    return _ResponsiveRow(
      isWide: isWide,
      gap: 36,
      children: <Widget>[copy, membersCard],
    );
  }
}

/// صف عضو واحد: دائرة بالحرف الأول، والاسم وموضوع التركيز، وشريط
/// تقدّم ونسبته المئوية.
class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member});

  final _Member member;

  @override
  Widget build(BuildContext context) {
    final int percent = (member.progress * 100).round();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: member.accent,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            member.initials,
            style: _heading(
              context,
              size: 21,
              color: AppColors.onLime,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      member.name,
                      style: _body(
                        context,
                        size: 16,
                        weight: FontWeight.w700,
                        color: context.text,
                      ),
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '$percent%',
                      style: _heading(context, size: 18, height: 1),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(member.focus, style: _body(context, size: 13)),
              const SizedBox(height: 9),
              _ProgressBar(
                value: member.progress,
                color: member.accent,
                height: 10,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 10) الأسئلة الشائعة
// ---------------------------------------------------------------------------

/// سؤال شائع واحد وإجابته.
class _FaqItem {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// قسم الأسئلة الشائعة: كل سؤال في ExpansionTile يُفتح ويُطوى
/// بحركة جاهزة من Flutter عند اللمس، داخل بطاقة واحدة مقسّمة بخطوط.
class _Faq extends StatelessWidget {
  const _Faq();

  static const List<_FaqItem> _items = <_FaqItem>[
    _FaqItem(
      question: 'Slovac مناسب لمين؟',
      answer:
          'لأي حد بيستعد لمسابقات البرمجة زي ICPC، سواء لسه بيبدأ '
          'من الصفر أو عنده خبرة وعايز يرفع سرعته ودقته. خطة التدريب '
          'بتتظبط على مستواك الحالي تلقائيًا.',
    ),
    _FaqItem(
      question: 'إيه الفرق بين الشرح البصري والـ Editorial العادي؟',
      answer:
          'الـ Editorial بيشرح الحل بالنص، إنما هنا الخوارزمية بتتحرك '
          'قدامك خطوة بخطوة على مثال حقيقي: تشوف العقد وهي بتتلوّن '
          'والحالات وهي بتتبني، فالفكرة بتثبت أسرع بكتير.',
    ),
    _FaqItem(
      question: 'أقدر أتدرّب مع فريقي والكوتش يتابعنا؟',
      answer:
          'أيوه، فيه شاشة فريق كاملة: الكوتش بيشوف تقدم كل عضو '
          'والموضوعات اللي محتاجة شغل، ويقدر يوزّع تدريبات مخصصة. '
          'وكودك يفضل خاص بيك لحد ما تسلّمه بنفسك.',
    ),
    _FaqItem(
      question: 'إيه اللغات المدعومة في مساحة الكود؟',
      answer:
          'أربع لغات: C++ وPython وJava وJavaScript، مع تشغيل فوري '
          'وحالات اختبار جاهزة لكل مسألة، وقياس لوقت التنفيذ والذاكرة '
          'بعد كل تسليم.',
    ),
    _FaqItem(
      question: 'المنصة مجانية؟',
      answer:
          'تقدر تعمل حساب وتبدأ مجانًا: الشرح البصري وخطة التدريب '
          'الأساسية وسباق الشبح متاحين من أول يوم، من غير بطاقة '
          'ائتمان ولا خطوات معقدة.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _SectionHeader(
          badge: 'الأسئلة الشائعة',
          title: 'عندك سؤال؟ غالبًا جاوبنا عليه',
          subtitle:
              'لو لسه عندك استفسار تاني، اعمل حساب وجرّب بنفسك، '
              'التجربة أسرع من أي شرح.',
          badgeColor: AppColors.lavender,
        ),
        BentoCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < _items.length; i++) ...<Widget>[
                ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  iconColor: context.text,
                  collapsedIconColor: context.subText,
                  title: Text(
                    _items[i].question,
                    style: _body(
                      context,
                      size: 17,
                      weight: FontWeight.w700,
                      color: context.text,
                    ),
                  ),
                  children: <Widget>[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        _items[i].answer,
                        style: _body(context, size: 15),
                      ),
                    ),
                  ],
                ),
                if (i != _items.length - 1)
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: context.isDark
                        ? Colors.white.withValues(alpha: 0.10)
                        : Colors.black.withValues(alpha: 0.08),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 11) بطاقة الدعوة الأخيرة
// ---------------------------------------------------------------------------

/// بطاقة الدعوة الأخيرة السوداء: عنوان وزر إنشاء حساب وSlo فوق
/// دائرة لافندر؛ نص ودائرة جنبًا إلى جنب واسعًا، ومكدّسان ومتمركزان
/// على الشاشات الضيقة والجوال.
class _FinalCta extends StatelessWidget {
  const _FinalCta({required this.isWide, required this.isMobile});

  final bool isWide;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final Widget copy = Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          'جاهز تحل أسرع؟',
          textAlign: isWide ? TextAlign.start : TextAlign.center,
          style: _heading(
            context,
            size: isMobile ? 36 : 52,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'اعمل حسابك في دقيقة، وابدأ أول شرح بصري النهارده. '
            'Slo مستنيك عند أول مسألة.',
            textAlign: isWide ? TextAlign.start : TextAlign.center,
            style: _body(
              context,
              size: 17,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ),
        const SizedBox(height: 26),
        PrimaryButton(
          label: 'اعمل حساب وابدأ مجانًا',
          icon: Icons.arrow_back,
          onPressed: () => context.go(AppRoutes.createAccount),
        ),
      ],
    );

    return BentoCard(
      color: AppColors.ink,
      padding: EdgeInsets.all(isMobile ? 28 : 44),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(child: copy),
                const SizedBox(width: 36),
                Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 220,
                      height: 220,
                      decoration: const BoxDecoration(
                        color: AppColors.lavender,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SloMascot(size: 170),
                  ],
                ),
              ],
            )
          : Column(
              children: <Widget>[
                Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 180,
                      height: 180,
                      decoration: const BoxDecoration(
                        color: AppColors.lavender,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SloMascot(size: 140),
                  ],
                ),
                const SizedBox(height: 26),
                copy,
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12) التذييل
// ---------------------------------------------------------------------------

/// التذييل: الشعار وجملة المنصة وروابط سريعة (قواعد التصميم والدخول
/// وإنشاء الحساب) وسطر ختامي بنقطة ليمونية.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Divider(
          height: 1,
          color: context.isDark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.black.withValues(alpha: 0.10),
        ),
        const SizedBox(height: 28),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.start,
          spacing: 32,
          runSpacing: 24,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SlovacLogo(size: 40, withWordmark: true),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Text(
                    'افهم المسألة بصريًا، وبعدين اكتب الحل بثقة.',
                    style: _body(context, size: 15),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _NavLink(
                  label: 'قواعد التصميم',
                  onTap: () => context.go(AppRoutes.designRules),
                ),
                _NavLink(
                  label: 'دخول',
                  onTap: () => context.go(AppRoutes.signIn),
                ),
                _NavLink(
                  label: 'اعمل حساب',
                  onTap: () => context.go(AppRoutes.createAccount),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 26),
        Row(
          children: <Widget>[
            Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Slovac — منصة تدريب ICPC بالعربي، من فريق بيحب المسابقات.',
                style: _body(context, size: 13),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
