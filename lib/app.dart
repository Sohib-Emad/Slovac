// Root widget of the Slovac app: theme, language, and navigation in
// one place. Any app-wide setting (not screen-specific) belongs here.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/l10n/app_locale.dart';
import 'core/router/app_router.dart';
import 'core/theme/slovac_theme.dart';

/// Slovac app entry: Arabic RTL, light/dark themes, go_router.
/// The Slovac app in Arabic right-to-left (RTL), with light and dark
/// themes and go_router navigation (route table in AppRouter).
class SlovacApp extends StatelessWidget {
  const SlovacApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild the whole app when the language changes so the direction
    // (Arabic RTL / English LTR) flips on every screen immediately.
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.current,
      builder: (context, locale, _) => MaterialApp.router(
        title: 'Slovac',
        debugShowCheckedModeBanner: false,
        // Light and dark themes come from SlovacTheme; light is the default
        // (ThemeMode.light) so screens match the Figma design on open.
        theme: SlovacTheme.light,
        darkTheme: SlovacTheme.dark,
        themeMode: ThemeMode.light,
        // Arabic is the default language, so the UI direction is RTL.
        // English is also supported as an extra option when needed.
        locale: locale,
        supportedLocales: const [Locale('ar'), Locale('en')],
        // Localization delegates make Flutter's built-in texts (Material and
        // Cupertino buttons and messages) follow the app language/direction.
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // All navigation goes through go_router; screens and routes are defined in AppRouter.
        routerConfig: AppRouter.router,
        // A global 0.92 text scale keeps the UI lighter and chicer on every
        // screen, multiplied by the user's font scale rather than replacing it.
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
