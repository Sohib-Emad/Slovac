import 'package:flutter/material.dart';

/// Slovac design tokens (from the Figma file / README design system).
abstract final class AppColors {
  static const paper = Color(0xFFECECEA);
  static const paperDark = Color(0xFF17181D);
  static const panel = Color(0xFFFFFFFF);
  static const panelDark = Color(0xFF23242C);
  static const ink = Color(0xFF111210);
  static const inkDark = Color(0xFFF2F2EC);
  static const ink2 = Color(0xFF6E7069);
  static const ink2Dark = Color(0xFFA3A49C);
  static const lime = Color(0xFFB9DD4E);
  static const limeDark = Color(0xFFC2E35C);
  static const lavender = Color(0xFFB3A6F0);
  static const codeBg = Color(0xFF141519);
  static const codeBgDark = Color(0xFF0E0F13);
  static const onLime = Color(0xFF111210);
  static const danger = Color(0xFFE5484D);
}

extension SlovacColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.paperDark : AppColors.paper;
  Color get card => isDark ? AppColors.panelDark : AppColors.panel;
  Color get text => isDark ? AppColors.inkDark : AppColors.ink;
  Color get subText => isDark ? AppColors.ink2Dark : AppColors.ink2;
}
