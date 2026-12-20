// Slovac UI language management: Arabic by default, English when toggled.
// The state is deliberately simple (ValueNotifier) so the app rebuilds itself
// immediately when the language button in the top bar is tapped, without
// losing the user's place or the current screen's state.

import 'package:flutter/material.dart';

/// Controller for the current UI language across the whole app.
abstract final class AppLocale {
  /// The current language; starts in Arabic, as the platform was designed.
  static final ValueNotifier<Locale> current =
      ValueNotifier<Locale>(const Locale('ar'));

  /// Whether the UI is currently in English.
  static bool get isEnglish => current.value.languageCode == 'en';

  /// Toggle the language between Arabic and English.
  static void toggle() {
    current.value = isEnglish ? const Locale('ar') : const Locale('en');
  }

  /// Set a specific language (for tests and explicit AR/EN buttons).
  static void set(String code) {
    current.value = Locale(code == 'en' ? 'en' : 'ar');
  }
}

/// Translation shortcut inside screens: context.t('Arabic label', 'Dashboard').
extension AppLocaleText on BuildContext {
  /// Picks the text according to the current UI language.
  String t(String arabic, String english) =>
      AppLocale.isEnglish ? english : arabic;

  /// Whether the current direction is left-to-right (English).
  bool get isLtr => AppLocale.isEnglish;
}

/// AR | EN language toggle button shown at the top of screens.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, this.dark = false});

  /// A dark version for the black bar in the code workspace.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocale.current,
      builder: (context, locale, _) {
        final english = locale.languageCode == 'en';
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: dark ? Colors.white12 : Colors.white,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _option(context, 'AR', !english),
              _option(context, 'EN', english),
            ],
          ),
        );
      },
    );
  }

  /// One language option inside the button; the selected one is a black or lime pill.
  Widget _option(BuildContext context, String label, bool selected) {
    return Material(
      color: selected
          ? (dark ? const Color(0xFFD9F24F) : const Color(0xFF151515))
          : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: () => AppLocale.set(label == 'EN' ? 'en' : 'ar'),
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? (dark ? const Color(0xFF151515) : Colors.white)
                  : (dark ? Colors.white70 : const Color(0xFF151515)),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
