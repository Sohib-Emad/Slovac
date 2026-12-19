// =============================================================================
// صفحة قواعد التصميم (Design Rules) لمنصة Slovac
// -----------------------------------------------------------------------------
// مرجع حيّ لهوية المنصة البصرية كما تُستخدم فعليًا في الشاشات الست
// عشرة: الشعار وSlo، ولوحات الألوان مع قيمها الست عشرية، والخطوط،
// والمكوّنات الجاهزة (أزرار وشارات وحقل نص وشريط تقدّم)، وقواعد سريعة.
// الهدف أن يرجع إليها أي عضو في الفريق قبل بناء شاشة جديدة.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/bento_card.dart';
import '../../../../core/widgets/buttons.dart';
import '../../../../core/widgets/pill_badge.dart';
import '../../../../core/widgets/slo_mascot.dart';
import '../../../../core/widgets/slovac_logo.dart';
import '../../../../core/widgets/slovac_text_field.dart';

/// Design rules: living reference for colors, typography, logo/mascot
/// and components — the same identity used across all 16 screens.
/// صفحة مرجعية حيّة لقواعد تصميم Slovac.
///
/// تعرض الشعار والتميمة والألوان والخطوط والمكوّنات الحقيقية نفسها
/// المستخدمة في بقية الشاشات، لا صورًا ثابتة، حتى يبقى المرجع صادقًا
/// دائمًا مع أي تعديل في الهوية.
class DesignRulesPage extends StatelessWidget {
  const DesignRulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // متحكّم تجريبي لحقل الإيميل في قسم المكوّنات؛ الغرض منه العرض
    // فقط، فلا تُقرأ قيمته ولا تُرسل لأي مكان.
    final demoController = TextEditingController();
    // قائمة قابلة للتمرير لأن الأقسام أطول من شاشة واحدة، بحشوة
    // موحّدة حول المحتوى كله.
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // الشريط العلوي: الشعار مع الاسم، وزر للعودة إلى الرئيسية.
            Row(
              children: [
                const SlovacLogo(size: 44, withWordmark: true),
                const Spacer(),
                SecondaryButton(
                  label: 'الرئيسية',
                  onPressed: () => context.go(AppRoutes.landing),
                ),
              ],
            ),
            const SizedBox(height: 28),
            // عنوان الصفحة ووصف مختصر لفكرة الهوية.
            Text(
              'قواعد التصميم',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            Text(
              'هوية Slovac: داشبورد شيك، كروت بينتو بيضاء، أرقام ضخمة، '
              'ليموني أساسي ولافندر ثانوي.',
              style: TextStyle(color: context.subText, fontSize: 17),
            ),
            const SizedBox(height: 28),
            // القسم الأول: الشعار وSlo بأحجام ونسخ مختلفة، مع ملف
            // الشعار الأصلي بصيغة SVG كما هو.
            _section(context, 'اللوجو وسلو', [
              Wrap(
                spacing: 24,
                runSpacing: 24,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const SlovacLogo(size: 90),
                  const SloMascot(size: 110),
                  const SloMascot(size: 110, bodyColor: Colors.white),
                  SvgPicture.asset('assets/slovac-logo.svg', width: 220),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'اللوجو حرف S مرسوم كتراك سباق بين نقطة لافندر ونقطة ليموني. '
                'سلو هو الشبح اللي بتتسابق معاه ووش السبلاش وصفحة 404.',
                style: TextStyle(color: context.subText),
              ),
            ]),
            // القسم الثاني: عيّنات الألوان الأساسية مع اسم كل لون في
            // الكود وقيمته الست عشرية لسهولة النسخ.
            _section(context, 'الألوان', [
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _swatch(context, 'paper', AppColors.paper, '#ECECEA'),
                  _swatch(context, 'panel', AppColors.panel, '#FFFFFF'),
                  _swatch(context, 'ink', AppColors.ink, '#111210'),
                  _swatch(context, 'lime', AppColors.lime, '#B9DD4E'),
                  _swatch(
                    context,
                    'lavender',
                    AppColors.lavender,
                    '#B3A6F0',
                  ),
                  _swatch(context, 'code-bg', AppColors.codeBg, '#141519'),
                ],
              ),
            ]),
            // القسم الثالث: Cairo للعناوين والأرقام الضخمة، وIBM Plex
            // Sans Arabic لنصوص الواجهة، والأرقام الجدولية باتجاه LTR.
            _section(context, 'الخطوط', [
              Text(
                'العناوين والأرقام الضخمة — Cairo',
                style: GoogleFonts.cairo(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'نصوص الواجهة بالعربي — IBM Plex Sans Arabic. '
                'الكود والأرقام الجدولية تفضل LTR.',
                style: TextStyle(fontSize: 17),
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '1500 · 0.42s · 12MB · AC',
                  style: GoogleFonts.cairo(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ]),
            // القسم الرابع: المكوّنات الحية كما تظهر في التطبيق:
            // أزرار وشارات وحقل نص وشريط تقدّم سميك مدوّر.
            _section(context, 'المكونات', [
              Wrap(
                spacing: 14,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  PrimaryButton(label: 'زر أساسي', onPressed: () {}),
                  SecondaryButton(label: 'زر ثانوي', onPressed: () {}),
                  const PillBadge(label: 'منصة تدريب ICPC بالعربي'),
                  const PillBadge(
                    label: 'VISUAL',
                    color: AppColors.lavender,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SlovacTextField(
                label: 'الإيميل',
                controller: demoController,
                hint: 'you@example.com',
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              const Text('شريط تقدم سميك مدوّر:'),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: const LinearProgressIndicator(
                  value: 0.68,
                  minHeight: 14,
                ),
              ),
            ]),
            // القسم الأخير: أهم قواعد الهوية في سطور قصيرة عملية.
            _section(context, 'قواعد سريعة', [
              _rule(
                'أكشن أساسي واحد في كل كارت، والليموني للتقدم والنجاح وCTA.',
              ),
              _rule('كروت بينتو بيضاء براديوس كبير على خلفية رمادي فاتح.'),
              _rule('الدارك مود تبديل توكنز، مش إعادة تصميم.'),
              _rule('RTL أولًا: مسافات start/end، والكود والأرقام LTR.'),
              _rule('موبايل 390 وديسكتوب 1440 من نفس المكونات.'),
            ]),
          ],
        ),
      ),
    );
  }

  // يغلّف كل قسم في بطاقة بينتو بيضاء بعنوان، حتى تتّسق الصفحة كلها
  // دون تكرار نفس التغليف عند كل قسم.
  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: BentoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }

  // عيّنة لون واحدة: مستطيل ملوّن مدوّر الحواف، وتحته اسم اللون
  // وقيمته الست عشرية باتجاه LTR لأنهما نص تقني إنجليزي.
  Widget _swatch(
    BuildContext context,
    String name,
    Color color,
    String hex,
  ) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 72,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: context.subText.withValues(alpha: 0.25),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '$name\n$hex',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  // سطر قاعدة واحدة: نقطة ليمونية صغيرة ثم نص القاعدة، مع محاذاة
  // النقطة مع أول سطر عند التفاف النص على أكثر من سطر.
  Widget _rule(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: CircleAvatar(radius: 5, backgroundColor: AppColors.lime),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
