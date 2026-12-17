import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/slo_mascot.dart';
import 'package:slovac/core/widgets/slovac_logo.dart';

// ---------------------------------------------------------------------------
// Shared form validators (Egyptian Arabic messages).
// ---------------------------------------------------------------------------

final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'اكتب الإيميل بتاعك';
  if (!_emailPattern.hasMatch(email)) return 'الإيميل شكله مش مظبوط';
  return null;
}

String? validatePassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'اكتب الباسورد';
  if (password.length < 6) return 'الباسورد لازم يكون 6 حروف على الأقل';
  return null;
}

String? validateName(String? value) {
  if ((value?.trim() ?? '').isEmpty) return 'اكتب اسمك';
  return null;
}

/// Builds a confirm-password validator bound to the original field.
String? Function(String?) confirmPasswordValidator(
  TextEditingController passwordController,
) {
  return (value) {
    if ((value ?? '').isEmpty) return 'أكّد الباسورد';
    if (value != passwordController.text) return 'الباسوردين مش زي بعض';
    return null;
  };
}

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

class AuthScaffold extends StatelessWidget {
  /// Big Cairo heading, e.g. 'تسجيل الدخول'.
  final String title;

  /// One-line explanation under the heading.
  final String subtitle;

  /// Route of the current page, used to highlight the active tab.
  final String activeRoute;

  final Widget child;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.activeRoute,
    required this.child,
  });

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
                  Center(
                    child: SloMascot(size: 110, bodyColor: AppColors.lime),
                  ),
                  const SizedBox(height: 12),
                  const Center(
                    child: SlovacLogo(size: 40, withWordmark: true),
                  ),
                  const SizedBox(height: 28),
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
                  _AuthTabs(tabs: _tabs, activeRoute: activeRoute),
                  const SizedBox(height: 20),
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
