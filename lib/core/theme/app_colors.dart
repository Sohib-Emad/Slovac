// رموز ألوان Slovac (Design Tokens) مأخوذة من ملف Figma ونظام التصميم.
// لا تستخدم ألوانًا مكتوبة يدويًّا في الشاشات؛ مرّ عبر هذه الثوابت أو عبر
// اختصارات BuildContext في أسفل الملف حتى يعمل الوضعان الفاتح والداكن معًا.

import 'package:flutter/material.dart';

/// Slovac design tokens (from the Figma file / README design system).
/// كل ألوان الهوية في مكان واحد. أغلب الألوان لها نسخة للوضع الفاتح ونسخة
/// مقابلة للوضع الداكن تحمل لاحقة Dark.
abstract final class AppColors {
  // خلفية التطبيق: رمادي فاتح جدًّا في الوضع الفاتح، وداكن هادئ في الليلي.
  static const paper = Color(0xFFECECEA);
  static const paperDark = Color(0xFF17181D);
  // سطح البطاقات (Bento): أبيض نقي فاتحًا، ورمادي داكن ليلًا.
  static const panel = Color(0xFFFFFFFF);
  static const panelDark = Color(0xFF23242C);
  // ألوان النص: ink للأساسي وink2 للثانوي الأفتح، ولكلٍّ منهما نسخة داكنة.
  static const ink = Color(0xFF111210);
  static const inkDark = Color(0xFFF2F2EC);
  static const ink2 = Color(0xFF6E7069);
  static const ink2Dark = Color(0xFFA3A49C);
  // لونا الهوية: الليموني (lime) هو الأساسي، واللافندر (lavender) ثانوي.
  // نسخة الليموني الداكنة أفتح قليلًا حتى يظل واضحًا على الخلفيات الداكنة.
  static const lime = Color(0xFFB9DD4E);
  static const limeDark = Color(0xFFC2E35C);
  static const lavender = Color(0xFFB3A6F0);
  // خلفية مناطق الكود: داكنة دائمًا حتى في الوضع الفاتح، كعادة محرّرات الكود.
  static const codeBg = Color(0xFF141519);
  static const codeBgDark = Color(0xFF0E0F13);
  // لون النص والأيقونات فوق الليموني: داكن دائمًا لأن الليموني فاتح في الوضعين.
  static const onLime = Color(0xFF111210);
  // لون الأخطاء والتنبيهات الخطرة (مثل حدود الحقول غير الصحيحة).
  static const danger = Color(0xFFE5484D);
}

/// اختصارات ألوان على BuildContext تختار اللون المناسب للوضع الحالي تلقائيًّا،
/// فلا تحتاج كل شاشة إلى فحص الوضع الداكن بنفسها. مثال: context.card لبطاقة،
/// وcontext.text للنص الأساسي، وcontext.bg لخلفية الشاشة.
extension SlovacColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get bg => isDark ? AppColors.paperDark : AppColors.paper;
  Color get card => isDark ? AppColors.panelDark : AppColors.panel;
  Color get text => isDark ? AppColors.inkDark : AppColors.ink;
  Color get subText => isDark ? AppColors.ink2Dark : AppColors.ink2;
}
