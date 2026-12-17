import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/create_account_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/design_rules/presentation/pages/design_rules_page.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
import '../../features/not_found/presentation/pages/not_found_page.dart';
import '../../features/placeholders/presentation/pages/placeholder_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';

/// Single route table mirroring the 16 screens + splash.
/// Teammates' screens are placeholders until their branches land.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.landing,
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        builder: (context, state) => const CreateAccountPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.designRules,
        builder: (context, state) => const DesignRulesPage(),
      ),
      // --- Teammates' screens (placeholders) ---
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Dashboard', owner: 'ميرون'),
      ),
      GoRoute(
        path: AppRoutes.analysis,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Analysis', owner: 'ميرون'),
      ),
      GoRoute(
        path: AppRoutes.race,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Race', owner: 'ميرون'),
      ),
      GoRoute(
        path: AppRoutes.problems,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Problems', owner: 'عبد الباقي'),
      ),
      GoRoute(
        path: AppRoutes.problemStatement,
        builder: (context, state) => const PlaceholderPage(
          title: 'Problem statement',
          owner: 'عبد الباقي',
        ),
      ),
      GoRoute(
        path: AppRoutes.workspace,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Code workspace', owner: 'عبد الباقي'),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Onboarding', owner: 'حنين'),
      ),
      GoRoute(
        path: AppRoutes.training,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Training', owner: 'حنين'),
      ),
      GoRoute(
        path: AppRoutes.team,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Team', owner: 'حنين'),
      ),
    ],
  );
}
