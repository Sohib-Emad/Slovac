// Slovac's light and dark themes, built from the color tokens in app_colors.dart.
// Core idea: dark mode is just a swap of color tokens, not a redesign.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Light + dark themes. Dark mode is a token swap, not a redesign.
/// Headings: Cairo. Body/UI: IBM Plex Sans Arabic.
/// The app's light and dark themes.
/// Fonts: Cairo for headings, IBM Plex Sans Arabic for text and UI elements.
abstract final class SlovacTheme {
  // Both modes are built by the same function so the definition is not duplicated
  // and they cannot drift apart by mistake; the only difference is the brightness passed in.
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  // Build the full theme from brightness alone.
  static ThemeData _build(Brightness brightness) {
    // 1) Pick the color tokens for the current mode once at the top, then use
    // them in every part of the theme below.
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.paperDark : AppColors.paper;
    final card = isDark ? AppColors.panelDark : AppColors.panel;
    final ink = isDark ? AppColors.inkDark : AppColors.ink;
    final ink2 = isDark ? AppColors.ink2Dark : AppColors.ink2;
    final lime = isDark ? AppColors.limeDark : AppColors.lime;

    // 2) Fonts: IBM Plex Sans Arabic as the base for all text, and a heading
    // function that turns any heading style into bold Cairo, keeping its original size.
    final body = GoogleFonts.ibmPlexSansArabicTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    TextStyle heading(TextStyle? base) =>
        GoogleFonts.cairo(textStyle: base, fontWeight: FontWeight.w800);

    // 3) Assemble the final theme from the colors and fonts chosen above.
    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      // Material color scheme: lime as primary and lavender as secondary, with
      // onPrimary/onSecondary being what is drawn on top of them.
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: lime,
        onPrimary: AppColors.onLime,
        secondary: AppColors.lavender,
        onSecondary: AppColors.ink,
        error: AppColors.danger,
        onError: Colors.white,
        surface: card,
        onSurface: ink,
      ),
      // Headings in Cairo, body text with a comfortable line height (1.6) suited to
      // Arabic, and small text in a lighter secondary color.
      textTheme: body.copyWith(
        displayLarge: heading(body.displayLarge),
        displayMedium: heading(body.displayMedium),
        headlineLarge: heading(body.headlineLarge),
        headlineMedium: heading(body.headlineMedium),
        headlineSmall: heading(body.headlineSmall),
        titleLarge: heading(body.titleLarge),
        bodyLarge: body.bodyLarge?.copyWith(color: ink, height: 1.6),
        bodyMedium: body.bodyMedium?.copyWith(color: ink, height: 1.6),
        bodySmall: body.bodySmall?.copyWith(color: ink2, height: 1.5),
      ),
      // Flat cards with no shadow and large corners (24) — the bento-style signature of Slovac.
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      // Pill-shaped input fields (radius 999 means fully rounded) with no border in the
      // normal state, a lime frame on focus, and red when there is an error.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: BorderSide(color: lime, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AppColors.danger, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
      // Lighter density: slightly smaller buttons and less padding, so the UI does not
      // look bulky and stays responsive on small and large screens.
      visualDensity: VisualDensity.compact,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          // An explicit Arabic font for buttons so Arabic text does not render as blocks
          // when the default font has no Arabic glyphs.
          textStyle: GoogleFonts.ibmPlexSansArabic(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          // An explicit Arabic font for buttons so Arabic text does not render as blocks
          // when the default font has no Arabic glyphs.
          textStyle: GoogleFonts.ibmPlexSansArabic(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        ),
      ),
      // Progress indicators in lime, with their track in the mode-appropriate background color.
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: lime,
        linearTrackColor: isDark ? AppColors.codeBgDark : AppColors.paper,
      ),
    );
  }
}
