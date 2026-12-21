// Slovac navigation route table, built with go_router.
// Each route in AppRoutes maps here to the screen it builds.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/create_account_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/analysis/presentation/pages/analysis_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/team/presentation/pages/join_team_page.dart';
import '../../features/team/presentation/pages/team_page.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
import '../../features/learning/presentation/pages/learning_path_page.dart';
import '../../features/learning/domain/entities/learning_lesson.dart';
import '../../features/learning/presentation/pages/lesson_page.dart';
import '../../features/not_found/presentation/pages/not_found_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/problem_statement/presentation/pages/problem_statement_page.dart';
import '../../features/problems/presentation/pages/problems_page.dart';
import '../../features/race/presentation/pages/race_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/training/presentation/pages/training_page.dart';
import '../../features/workspace/presentation/pages/workspace_page.dart';
import '../supabase/supabase_config.dart';
import 'app_routes.dart';
import 'last_problem.dart';

/// Single route table mirroring the 16 screens + splash.
/// A single route table matching the sixteen screens plus the splash screen.
/// All sixteen screens are built with their routes, including Miron's
/// three screens (training dashboard, analysis, and ghost race).
/// Inner screens are protected by an auth guard: without a signed-in
/// session the user is redirected to the sign-in screen. Public pages
/// (splash, landing, and auth) are always open, and if the
/// backend fails to initialize (as in tests) the guard blocks nothing.
abstract final class AppRouter {
  // One shared router instance used by the whole app (passed in app.dart).
  static final GoRouter router = GoRouter(
    // The first screen when the app opens is the splash screen.
    initialLocation: AppRoutes.splash,
    // Auth guard: inner screens require a real signed-in session.
    redirect: (context, state) {
      const publicRoutes = {
        AppRoutes.splash,
        AppRoutes.landing,
        AppRoutes.signIn,
        AppRoutes.createAccount,
        AppRoutes.forgotPassword,
        AppRoutes.resetPassword,
        AppRoutes.joinTeam,
      };
      if (!SupabaseConfig.isReady) return null;
      final signedIn = SupabaseConfig.isSignedIn;
      final location = state.matchedLocation;
      if (!signedIn && !publicRoutes.contains(location)) {
        return AppRoutes.signIn;
      }
      if (signedIn &&
          (location == AppRoutes.splash ||
              location == AppRoutes.signIn ||
              location == AppRoutes.createAccount)) {
        // When a signed-in user first opens the site, it opens on the dashboard;
        // the learning path is a section reached from there or from the sidebar.
        // If a team invite is pending, complete the join after authentication.
        final pending = PendingInvite.code;
        if (pending != null && pending.isNotEmpty) {
          return '${AppRoutes.joinTeam}?code=$pending';
        }
        return AppRoutes.dashboard;
      }
      return null;
    },
    // Any unknown route (404) shows a "not found" page instead of an error screen.
    errorBuilder: (context, state) => const NotFoundPage(),
    // --- Sohib's finished screens ---
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _fadePage(state, const SplashPage()),
      ),
      GoRoute(
        path: AppRoutes.landing,
        pageBuilder: (context, state) => _fadePage(state, const LandingPage()),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        pageBuilder: (context, state) => _fadePage(state, const SignInPage()),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        pageBuilder: (context, state) =>
            _fadePage(state, const CreateAccountPage()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) =>
            _fadePage(state, const ForgotPasswordPage()),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        pageBuilder: (context, state) =>
            _fadePage(state, const ResetPasswordPage()),
      ),
      // Miron's three screens: training dashboard, analysis, and ghost race,
      // each in its own file inside its feature folder.
      GoRoute(
        path: AppRoutes.dashboard,
        pageBuilder: (context, state) =>
            _fadePage(state, const DashboardPage()),
      ),
      GoRoute(
        path: AppRoutes.analysis,
        pageBuilder: (context, state) => _fadePage(state, const AnalysisPage()),
      ),
      GoRoute(
        path: AppRoutes.race,
        pageBuilder: (context, state) => _fadePage(state, const RacePage()),
      ),
      GoRoute(
        path: AppRoutes.problems,
        // A search in the link (?q=...) is read and applied, not ignored.
        pageBuilder: (context, state) => _fadePage(
          state,
          ProblemsPage(
            initialQuery: state.uri.queryParameters['q'] ?? '',
          ),
        ),
      ),
      // Without an explicit code, both screens reopen the last problem
      // the student was on instead of a hardcoded one.
      GoRoute(
        path: AppRoutes.problemStatement,
        pageBuilder: (context, state) {
          LastProblem.remember(state.uri.queryParameters['code']);
          return _fadePage(
            state,
            ProblemStatementPage(problemCode: LastProblem.code),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.workspace,
        pageBuilder: (context, state) {
          LastProblem.remember(state.uri.queryParameters['code']);
          return _fadePage(
            state,
            WorkspacePage(problemCode: LastProblem.code),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _fadePage(state, const OnboardingPage()),
      ),
      GoRoute(
        path: AppRoutes.training,
        pageBuilder: (context, state) => _fadePage(state, const TrainingPage()),
      ),
      GoRoute(
        path: AppRoutes.joinTeam,
        pageBuilder: (context, state) => _fadePage(
          state,
          JoinTeamPage(code: state.uri.queryParameters['code'] ?? ''),
        ),
      ),
      // The learning path and its lesson: the core of the product for beginners,
      // protected by authentication like the other inner screens.
      GoRoute(
        path: AppRoutes.learning,
        pageBuilder: (context, state) =>
            _fadePage(state, const LearningPathPage()),
      ),
      GoRoute(
        path: AppRoutes.lesson,
        pageBuilder: (context, state) => _fadePage(
          state,
          LessonPage(
            slug: state.uri.queryParameters['slug'] ?? 'intro-io',
            review: state.uri.queryParameters['review'] == '1',
            language: state.uri.queryParameters['lang'] == null
                ? null
                : ProgrammingLanguage.fromDb(state.uri.queryParameters['lang']),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.team,
        pageBuilder: (context, state) => _fadePage(state, const TeamPage()),
      ),
    ],
  );
}

/// A transition page with no sideways motion: only a very light fade, per
/// Sohib's request that moving between screens stay instant and smooth, with no slide.
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 120),
    reverseTransitionDuration: const Duration(milliseconds: 80),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}
