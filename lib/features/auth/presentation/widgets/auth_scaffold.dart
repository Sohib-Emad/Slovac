// ==========================================================================
// ملف: الهيكل المشترك لشاشات المصادقة وأدواتها
// --------------------------------------------------------------------------
// الغرض: كل ما تشترك فيه شاشات المصادقة الأربع في مكان واحد: دوال
// التحقق من حقول النماذج، والهيكل البصري (التميمة والشعار والعنوان
// وتبويبات التنقل)، وشريط الخطأ الذي يظهر أعلى النموذج عند الفشل.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/slo_mascot.dart';
import 'package:slovac/core/widgets/slovac_logo.dart';

// ---------------------------------------------------------------------------
// Shared form validators (Egyptian Arabic messages).
// ---------------------------------------------------------------------------
// دوال التحقق المشتركة من حقول نماذج المصادقة: كل دالة تعيد null عند
// صحة الإدخال، أو رسالة خطأ تظهر تحت الحقل عند الخطأ. رسائل الواجهة
// بالعامية المصرية كما هي، والتحقق هنا شكلي فقط (صيغة وطول)؛ أما
// التحقق الحقيقي من البيانات فمسؤولية الخادم لاحقًا.

// نمط مبسّط لصيغة البريد الإلكتروني: أحرف ونقاط قبل @ ونطاق بعدها.
final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');

/// التحقق من البريد: مطلوب، وبصيغة name@domain.tld تقريبًا.
String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'اكتب الإيميل بتاعك';
  if (!_emailPattern.hasMatch(email)) return 'الإيميل شكله مش مظبوط';
  return null;
}

/// التحقق من كلمة المرور: مطلوبة، و6 أحرف على الأقل.
String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'اكتب الباسورد';
  if (password.length < 6) return 'الباسورد لازم يكون 6 حروف على الأقل';
  return null;
}

/// التحقق من الاسم: مطلوب، ولا يكفي أن يكون مسافات فقط.
String? validateName(String? value) {
  if ((value?.trim() ?? '').isEmpty) return 'اكتب اسمك';
  return null;
}

/// Builds a confirm-password validator bound to the original field.
/// بالعربية: يبني دالة تحقق لحقل «تأكيد كلمة المرور» تقارن قيمته
/// بكلمة المرور الأصلية لحظة الإرسال، فتكشف أي اختلاف بينهما.
String? Function(String?) confirmPasswordValidator(
  TextEditingController passwordController,
) {
  return (value) {
    if ((value ?? '').isEmpty) return 'أكّد الباسورد';
    if (value != passwordController.text) return 'الباسوردين مش زي بعض';
    return null;
  };
}

/// التحقق من رمز إعادة التعيين: 6 أرقام بالضبط، لا أكثر ولا أقل.
String? validateResetCode(String? value) {
  final code = value?.trim() ?? '';
  if (code.isEmpty) return 'اكتب الكود اللي وصلك';
  if (!RegExp(r'^\d{6}$').hasMatch(code)) return 'الكود 6 أرقام';
  return null;
}

// ---------------------------------------------------------------------------
// Scaffold shared by the four auth pages: Slo + logo header, eyebrow,
// heading, tab pills, then the page's own card.
// ---------------------------------------------------------------------------
// الهيكل المشترك للشاشات الأربع: التميمة Slo والشعار، وكلمة «الحساب»
// التعريفية، والعنوان والوصف، وتبويبات التنقل، ثم محتوى الشاشة نفسها.

/// هيكل بصري موحّد لشاشات المصادقة الأربع حتى تبدو كعائلة واحدة.
///
/// تستقبل العنوان والوصف ومسار الشاشة الحالية لتمييز تبويبها،
/// ومحتوى الشاشة (بطاقة النموذج وما تحتها) في [child].
class AuthScaffold extends StatelessWidget {
  /// Big Cairo heading, e.g. 'تسجيل الدخول'.
  final String title;

  /// One-line explanation under the heading.
  final String subtitle;

  /// Route of the current page, used to highlight the active tab.
  final String activeRoute;

  /// محتوى الشاشة نفسه: بطاقة النموذج والروابط أسفلها.
  final Widget child;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.activeRoute,
    required this.child,
  });

  // التبويبات الثلاثة على صورة (العنوان، المسار). شاشة إعادة تعيين
  // كلمة المرور ليست تبويبًا؛ تُفتح من بطاقة التأكيد وتُبقي تبويب
  // «نسيت كلمة المرور» مميّزًا لأنها تكملة للعملية نفسها.
  static const List<(String, String)> _tabs = [
    ('تسجيل الدخول', AppRoutes.signIn),
    ('حساب جديد', AppRoutes.createAccount),
    ('نسيت الباسورد', AppRoutes.forgotPassword),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // التميمة Slo ثم شعار Slovac في أعلى الشاشة.
                  Center(
                    child: SloMascot(size: 110, bodyColor: AppColors.lime),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: SlovacLogo(size: 40, withWordmark: true),
                  ),
                  const SizedBox(height: 28),
                  // كلمة تعريفية صغيرة فوق العنوان الرئيسي.
                  Text(
                    'الحساب',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: context.subText,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: context.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.subText,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // تبويبات التنقل بين شاشات تسجيل الدخول وإنشاء الحساب
                  // ونسيت كلمة المرور.
                  _AuthTabs(tabs: _tabs, activeRoute: activeRoute),
                  const SizedBox(height: 20),
                  // محتوى الشاشة الحالية: بطاقة النموذج وما تحتها.
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// صف التبويبات: كل تبويب يأخذ عرضًا متساويًا، والضغط على تبويب غير
// نشط ينقل إلى شاشته بـ go (استبدال الشاشة الحالية لا تكديس فوقها)،
// أما التبويب النشط فلا يستجيب للضغط لأنه الشاشة الحالية أصلًا.
class _AuthTabs extends StatelessWidget {
  final List<(String, String)> tabs;
  final String activeRoute;

  const _AuthTabs({required this.tabs, required this.activeRoute});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (label, route) in tabs) ...[
          Expanded(
            child: _AuthTab(
              label: label,
              active: route == activeRoute,
              onTap: route == activeRoute
                  ? null
                  : () => context.go(route),
            ),
          ),
          if (route != tabs.last.$2) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

// تبويب واحد على هيئة حبة (Pill): النشط داكن ومميّز، وغيره هادئ.
class _AuthTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _AuthTab({required this.label, required this.active, this.onTap});

  @override
  Widget build(BuildContext context) {
    // Active tab is a black pill; on dark surfaces flip to lime so it
    // still reads as "selected" against the dark background.
    final activeBg = context.isDark ? AppColors.lime : AppColors.ink;
    final activeFg = context.isDark ? AppColors.onLime : Colors.white;
    return Material(
      color: active ? activeBg : context.card,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: active ? activeFg : context.subText,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );
  }
}

/// Inline error card shown above a form when an auth action fails.
/// بالعربية: شريط خطأ أحمر خفيف يظهر أعلى النموذج بعد فشل العملية،
/// ويحمل رسالة المستودع كما هي حتى يعرف المستخدم ما الذي حدث.
class AuthErrorBanner extends StatelessWidget {
  final String message;

  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: error.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: error.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: error, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: error,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
