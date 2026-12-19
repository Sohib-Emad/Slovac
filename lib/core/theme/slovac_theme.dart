// ثيما Slovac الفاتح والداكن مبنيّان من رموز الألوان في app_colors.dart.
// الفكرة الأساسية: الوضع الداكن مجرد تبديل رموز ألوان، لا إعادة تصميم.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Light + dark themes. Dark mode is a token swap, not a redesign.
/// Headings: Cairo. Body/UI: IBM Plex Sans Arabic.
/// ثيما التطبيق الفاتح والداكن.
/// الخطوط: Cairo للعناوين، وIBM Plex Sans Arabic للنصوص وعناصر الواجهة.
abstract final class SlovacTheme {
  // الوضعان يُبنيان من الدالة نفسها حتى لا يتكرّر التعريف ويختلفا بالخطأ؛
  // الفرق الوحيد بينهما هو درجة السطوع الممرّرة.
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  // بناء الثيم كاملًا انطلاقًا من درجة السطوع فقط.
  static ThemeData _build(Brightness brightness) {
    // ١) اختيار رموز الألوان المناسبة للوضع الحالي مرة واحدة في الأعلى،
    // ثم استخدامها في كل أجزاء الثيم بالأسفل.
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.paperDark : AppColors.paper;
    final card = isDark ? AppColors.panelDark : AppColors.panel;
    final ink = isDark ? AppColors.inkDark : AppColors.ink;
    final ink2 = isDark ? AppColors.ink2Dark : AppColors.ink2;
    final lime = isDark ? AppColors.limeDark : AppColors.lime;

    // ٢) الخطوط: IBM Plex Sans Arabic أساسًا لكل النصوص، ودالة heading تحوّل
    // أي نمط عنوان إلى Cairo بوزن عريض مع الاحتفاظ بحجمه الأصلي.
    final body = GoogleFonts.ibmPlexSansArabicTextTheme(
      ThemeData(brightness: brightness).textTheme,
    );
    TextStyle heading(TextStyle? base) =>
        GoogleFonts.cairo(textStyle: base, fontWeight: FontWeight.w800);

    // ٣) تجميع الثيم النهائي من الألوان والخطوط المختارة أعلاه.
    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      // مخطّط ألوان Material: الليموني لون أساسي واللافندر ثانوي،
      // وألوان onPrimary/onSecondary هي ما يُرسم فوقهما.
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
      // العناوين بخط Cairo، والنصوص بارتفاع سطر مريح (1.6) يناسب العربية،
      // والنص الصغير بلون ثانوي أفتح.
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
      // بطاقات مسطّحة بلا ظل وبزوايا كبيرة (24) — بصمة أسلوب Bento في Slovac.
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      // حقول إدخال على شكل كبسولة (نصف قطر 999 يعني استدارة كاملة) بلا حدود في
      // الحالة العادية، وإطار ليموني عند التركيز وأحمر عند وجود خطأ.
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
      // كثافة أخف: أزرار أصغر درجة وحشوة أقل، حتى لا تبدو الواجهة ضخمة
      // على العين وتبقى متجاوبة على الشاشات الصغيرة والكبيرة.
      visualDensity: VisualDensity.compact,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          // خط عربي صريح للأزرار حتى لا يظهر النص العربي بلوكات
          // عندما لا يملك الخط الافتراضي حروفًا عربية.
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
          // خط عربي صريح للأزرار حتى لا يظهر النص العربي بلوكات
          // عندما لا يملك الخط الافتراضي حروفًا عربية.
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
      // مؤشرات التقدّم بالليموني، ومسارها بلون الخلفية المناسب للوضع.
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: lime,
        linearTrackColor: isDark ? AppColors.codeBgDark : AppColors.paper,
      ),
    );
  }
}
