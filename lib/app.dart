// الودجت الجذر لتطبيق Slovac: يجمع الثيم واللغة والتنقّل في مكان واحد.
// أي إعداد عام يخصّ التطبيق كله (لا شاشة بعينها) مكانه هنا.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router/app_router.dart';
import 'core/theme/slovac_theme.dart';

/// Slovac app entry: Arabic RTL, light/dark themes, go_router.
/// تطبيق Slovac بالعربية من اليمين لليسار (RTL)، بثيم فاتح وداكن،
/// وتنقّل عبر go_router (جدول المسارات في AppRouter).
class SlovacApp extends StatelessWidget {
  const SlovacApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Slovac',
      debugShowCheckedModeBanner: false,
      // الثيم الفاتح والداكن من SlovacTheme، وThemeMode.system تعني أن التطبيق
      // يتبع إعداد الجهاز تلقائيًّا بدل فرض وضع معيّن على المستخدم.
      theme: SlovacTheme.light,
      darkTheme: SlovacTheme.dark,
      themeMode: ThemeMode.system,
      // العربية هي اللغة الافتراضية، وبالتالي اتجاه الواجهة RTL تلقائيًّا.
      // الإنجليزية مدعومة أيضًا كخيار إضافي عند الحاجة.
      locale: const Locale('ar'),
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
    );
  }
}
