// Slovac color tokens (design tokens) taken from the Figma file and design system.
// Do not use hand-written colors in screens; go through these constants or the
// BuildContext shortcuts at the bottom of the file so light and dark modes both work.

import 'package:flutter/material.dart';

/// Slovac design tokens (from the Figma file / README design system).
/// All brand colors in one place. Most colors have a light-mode version and a
/// matching dark-mode version carrying the Dark suffix.
abstract final class AppColors {
  // App background: very light gray in light mode, calm dark at night.
  static const paper = Color(0xFFECECEA);
  static const paperDark = Color(0xFF17181D);
  // Card surface (bento): pure white in light mode, dark gray at night.
  static const panel = Color(0xFFFFFFFF);
  static const panelDark = Color(0xFF23242C);
  // Text colors: ink for primary and ink2 for lighter secondary, each with a dark version.
  static const ink = Color(0xFF111210);
  static const inkDark = Color(0xFFF2F2EC);
  static const ink2 = Color(0xFF6E7069);
  static const ink2Dark = Color(0xFFA3A49C);
  // Brand colors: lime is primary and lavender is secondary.
  // The dark lime is slightly lighter so it stays clear on dark backgrounds.
  static const lime = Color(0xFFB9DD4E);
  static const limeDark = Color(0xFFC2E35C);
  static const lavender = Color(0xFFB3A6F0);
  // Code-area background: always dark, even in light mode, as code editors usually are.
  static const codeBg = Color(0xFF141519);
  static const codeBgDark = Color(0xFF0E0F13);
  // Text and icon color on top of lime: always dark, because lime is light in both modes.
  static const onLime = Color(0xFF111210);
  // Color for errors and dangerous alerts (such as invalid field borders).
  static const danger = Color(0xFFE5484D);
  // A secondary surface slightly lighter than the background, used for inner panels
  // inside white cards (such as the step-explanation panel and hints column) and gray tags.
  static const surfaceAlt = Color(0xFFF4F4F1);
  static const surfaceAltDark = Color(0xFF1D1E25);
  // Color of borders and thin dividers between table rows and inside cards.
  static const border = Color(0xFFE2E2DC);
  static const borderDark = Color(0xFF33343E);
  // A deeper lavender than the secondary color, used for graph edges and the goal
  // node ring so they stay clear on a white background.
  static const lavenderDeep = Color(0xFF8F7FE8);
  // Pale lime for calm alert backgrounds (such as the "quick rule" card).
  static const limePale = Color(0xFFEEF6D8);
  static const limePaleDark = Color(0xFF2A3319);
  // The pale lime outer frame around the app shell in the Figma frames, and the
  // background of the black shell holding the sidebar and content area.
  static const outerFrame = Color(0xFFD7E29B);
  static const shell = Color(0xFF101010);
}

/// Color shortcuts on BuildContext that pick the right color for the current mode
/// automatically, so no screen has to check dark mode itself. Example: context.card
/// for a card, context.text for primary text, and context.bg for the screen background.
extension SlovacColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.paperDark : AppColors.paper;
  Color get card => isDark ? AppColors.panelDark : AppColors.panel;
  Color get text => isDark ? AppColors.inkDark : AppColors.ink;
  Color get subText => isDark ? AppColors.ink2Dark : AppColors.ink2;
  // The secondary surface, borders, and pale lime switch with the mode like the other tokens.
  Color get surfaceAlt =>
      isDark ? AppColors.surfaceAltDark : AppColors.surfaceAlt;
  Color get borderColor => isDark ? AppColors.borderDark : AppColors.border;
  Color get limePale => isDark ? AppColors.limePaleDark : AppColors.limePale;
}
