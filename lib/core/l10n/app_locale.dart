// إدارة لغة واجهة Slovac: عربي افتراضيًا وإنجليزي عند التبديل.
// الحالة بسيطة عمدًا (ValueNotifier) حتى يعيد التطبيق بناء نفسه
// فورًا عند الضغط على زرار اللغة في الشريط العلوي، من غير ما
// نفقد مكان المستخدم أو حالة الشاشة الحالية.

import 'package:flutter/material.dart';

/// متحكم لغة الواجهة الحالي لكل التطبيق.
abstract final class AppLocale {
  /// اللغة الحالية؛ تبدأ بالعربية كما صُممت المنصة.
  static final ValueNotifier<Locale> current =
      ValueNotifier<Locale>(const Locale('ar'));

  /// هل الواجهة إنجليزية الآن؟
  static bool get isEnglish => current.value.languageCode == 'en';

  /// تبديل اللغة بين العربية والإنجليزية.
  static void toggle() {
    current.value = isEnglish ? const Locale('ar') : const Locale('en');
  }

  /// تعيين لغة بعينها (للتيستات ولأزرار AR/EN الصريحة).
  static void set(String code) {
    current.value = Locale(code == 'en' ? 'en' : 'ar');
  }
}

/// اختصار ترجمة داخل الشاشات: context.t('لوحة التحكم', 'Dashboard').
extension AppLocaleText on BuildContext {
  /// يختار النص بحسب لغة الواجهة الحالية.
  String t(String arabic, String english) =>
      AppLocale.isEnglish ? english : arabic;

  /// هل الاتجاه الحالي من الشمال لليمين (إنجليزي)؟
  bool get isLtr => AppLocale.isEnglish;
}

/// زرار تبديل اللغة AR | EN يظهر أعلى الشاشات.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, this.dark = false});

  /// نسخة داكنة للشريط الأسود في مساحة الكود.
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

  /// خيار لغة واحد داخل الزرار؛ المختار كبسولة سوداء أو ليمونية.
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
