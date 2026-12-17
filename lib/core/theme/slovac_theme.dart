import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Light + dark themes. Dark mode is a token swap, not a redesign.
/// Headings: Cairo. Body/UI: IBM Plex Sans Arabic.
abstract final class SlovacTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.paperDark : AppColors.paper;
    final card = isDark ? AppColors.panelDark : AppColors.panel;
    final ink = isDark ? AppColors.inkDark : AppColors.ink;
    final ink2 = isDark ? AppColors.ink2Dark : AppColors.ink2;
    final lime = isDark ? AppColors.limeDark : AppColors.lime;

    final body = GoogleFonts.ibmPlexSansArabicTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    TextStyle heading(TextStyle? base) =>
        GoogleFonts.cairo(textStyle: base, fontWeight: FontWeight.w800);

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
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
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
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
            const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: lime,
        linearTrackColor: isDark ? AppColors.codeBgDark : AppColors.paper,
      ),
    );
  }
}
