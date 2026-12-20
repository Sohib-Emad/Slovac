// Slovac's two main pill-shaped buttons: primary lime and secondary outlined.
// Use them instead of building new buttons in screens so the look stays unified.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

/// Lime pill primary action. One per card/screen section.
/// The primary lime action button, pill-shaped.
/// Prefer only one primary button per card or section so the most important action stays clear.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  // expanded makes the button span the full container width (useful in forms and
  // on mobile); without it, the button takes only its content width.
  final bool expanded;
  // While loading, the button is disabled and shows a spinner instead of text so it is not tapped twice.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      // Passing null disables a button in Flutter; we use that while loading.
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.lime,
        foregroundColor: AppColors.onLime,
        // A slightly duller color when disabled, so the button looks unavailable without disappearing.
        disabledBackgroundColor: AppColors.lime.withValues(alpha: 0.55),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      // Content: a loading indicator while waiting, or an optional icon followed by the button text.
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.onLime,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(label),
              ],
            ),
    );
    // Expansion is optional, as explained at the expanded definition above.
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Outlined pill secondary action.
/// A secondary outlined pill action button, for less important options beside the primary.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        // Its colors follow the theme (semi-transparent text and border), so it works in both modes.
        foregroundColor: context.text,
        side: BorderSide(color: context.subText.withValues(alpha: 0.45)),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 18),
        shape: const StadiumBorder(),
        textStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: 8),
          ],
          Text(label),
        ],
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
