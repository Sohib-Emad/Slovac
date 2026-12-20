// Slovac's numbered journey strip: it answers "where am I, and what do I do?" on every screen.
//
// The journey is the same everywhere: understand the scene, try the example, write
// the solution, submit and see the result. The current step is prominent lime, done
// ones black, and upcoming ones light, so the student always knows their place and next step.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../l10n/app_locale.dart';
import '../theme/app_colors.dart';

/// A strip of the four journey steps with the current step highlighted.
class JourneyStrip extends StatelessWidget {
  const JourneyStrip({super.key, required this.activeStep});

  /// The current step number, from zero to three.
  final int activeStep;

  @override
  Widget build(BuildContext context) {
    final steps = [
      context.t('افهم المشهد', 'Understand the scene'),
      context.t('جرّب المثال', 'Try the example'),
      context.t('اكتب الحل', 'Write the solution'),
      context.t('سلّم وشوف النتيجة', 'Submit and see the result'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < steps.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: i == activeStep
                    ? AppColors.lime
                    : (i < activeStep ? AppColors.ink : context.bg),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == activeStep
                          ? AppColors.ink
                          : (i < activeStep
                              ? AppColors.lime
                              : context.subText.withValues(alpha: 0.25)),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      i < activeStep ? '✓' : '${i + 1}',
                      style: GoogleFonts.cairo(
                        color: i == activeStep ? AppColors.lime : AppColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    steps[i],
                    style: GoogleFonts.ibmPlexSansArabic(
                      color: i < activeStep ? Colors.white : AppColors.ink,
                      fontSize: 13.5,
                      fontWeight:
                          i == activeStep ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (i != steps.length - 1)
              Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: context.subText,
              ),
          ],
        ],
      ),
    );
  }
}
