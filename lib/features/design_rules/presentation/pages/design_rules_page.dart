// =============================================================================
// Design Rules page for the Slovac platform
// -----------------------------------------------------------------------------
// A live reference for the platform's visual identity as actually used across the sixteen
// screens: the logo and Slo, color palettes with their hex values, fonts,
// and ready components (buttons, badges, a text field, and a progress bar), and quick rules.
// The goal is for any team member to refer to it before building a new screen.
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
/// Live reference page for Slovac design rules.
///
/// Shows the logo, mascot, colors, fonts, and the same real components
/// used in the rest of the screens, not static images, so the reference stays honest
/// always with any identity change.
class DesignRulesPage extends StatelessWidget {
  const DesignRulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock controller for the email field in the components section; its purpose is display
    // only, so its value is neither read nor sent anywhere.
    final demoController = TextEditingController();
    // Scrollable list because the sections are longer than one screen, with unified
    // padding around all the content.
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Top bar: the logo with the name, and a button to return home.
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
            // Page title and a brief description of the identity idea.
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
            // First section: the logo and Slo in different sizes and versions, with the original
            // logo file in SVG format as-is.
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
            // Second section: primary color swatches with each color's name in
            // the code and its hex value for easy copying.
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
            // Third section: Cairo for headings and huge numbers, IBM Plex
            // Sans Arabic for UI text, and tabular numbers in LTR direction.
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
            // Fourth section: the live components as they appear in the app:
            // buttons, badges, a text field, and a thick rounded progress bar.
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
            // Last section: the most important identity rules in short practical lines.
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

  // Wraps each section in a white bento card with a title, so the whole page is consistent
  // without repeating the same wrapping at every section.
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

  // One color swatch: a rounded colored rectangle, with the color name below it
  // and its hex value in LTR direction because they are English technical text.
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

  // One rule line: a small lime dot, then the rule text, with the dot aligned
  // with the first line when the text wraps over more than one line.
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
