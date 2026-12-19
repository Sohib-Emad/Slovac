// الودجت الجذر لتطبيق Slovac: يجمع الثيم واللغة والتنقّل في مكان واحد.
// أي إعداد عام يخصّ التطبيق كله (لا شاشة بعينها) مكانه هنا.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/app_locale.dart';
import 'core/router/app_router.dart';
import 'core/theme/slovac_theme.dart';

/// Slovac app entry: Arabic RTL, light/dark themes, go_router.
/// تطبيق Slovac بالعربية من اليمين لليسار (RTL)، بثيم فاتح وداكن،
/// وتنقّل عبر go_router (جدول المسارات في AppRouter).
class SlovacApp extends StatelessWidget {
  const SlovacApp({super.key});

  @override
  Widget build(BuildContext context) {
    // إعادة بناء التطبيق كله عند تبديل اللغة حتى ينعكس الاتجاه
    // (RTL عربي / LTR إنجليزي) على كل الشاشات فورًا.
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.current,
      builder: (context, locale, _) => MaterialApp.router(
        title: 'Slovac',
        debugShowCheckedModeBanner: false,
        // الثيم الفاتح والداكن من SlovacTheme، والوضع الافتراضي فاتح
        // (ThemeMode.light) حتى تطابق الشاشات تصميم Figma عند الفتح.
        theme: SlovacTheme.light,
        darkTheme: SlovacTheme.dark,
        themeMode: ThemeMode.light,
        // العربية هي اللغة الافتراضية، وبالتالي اتجاه الواجهة RTL تلقائيًّا.
        // الإنجليزية مدعومة أيضًا كخيار إضافي عند الحاجة.
        locale: locale,
        supportedLocales: const [Locale('ar'), Locale('en')],
        // مندوبو الترجمة: يجعلون نصوص فلاتر الافتراضية (أزرار Material وCupertino
        // ورسائلها) تظهر بلغة التطبيق واتجاهها الصحيح.
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // التنقّل كله عبر go_router؛ تعريف الشاشات ومساراتها في AppRouter.
        routerConfig: AppRouter.router,
        // تصغير عام درجة واحدة (0.92) للنصوص حتى تبدو الواجهة أخف وأشيك
        // على كل الشاشات، مع ضربها في مقياس خط المستخدم لا إلغائه.
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: TextScaler.linear(
                media.textScaler.scale(1) * 0.92,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}
