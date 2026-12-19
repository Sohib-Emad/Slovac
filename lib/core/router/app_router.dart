// جدول مسارات التنقّل في Slovac باستخدام go_router.
// كل مسار من AppRoutes يقابله هنا بناء الشاشة الخاصة به.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/create_account_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/analysis/presentation/pages/analysis_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/design_rules/presentation/pages/design_rules_page.dart';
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

/// Single route table mirroring the 16 screens + splash.
/// جدول مسارات واحد يطابق الشاشات الست عشرة إضافة إلى شاشة البداية.
/// كل الشاشات الست عشرة مبنية بمساراتها، بما فيها شاشات ميرون
/// الثلاث (لوحة التدريب والتحليل وسباق الشبح).
/// الشاشات الداخلية محمية بحارس مصادقة: من غير جلسة دخول يُحوَّل
/// المستخدم لشاشة تسجيل الدخول. الصفحات العامة (البداية والهبوط
/// والمصادقة وقواعد التصميم) مفتوحة دائمًا، وعند تعذّر تهيئة
/// الباكاند (كما في التيستات) لا يحجب الحارس أي شاشة.
abstract final class AppRouter {
  // نسخة واحدة ثابتة من الراوتر يستخدمها التطبيق كله (تُمرَّر في app.dart).
  static final GoRouter router = GoRouter(
    // أول شاشة عند فتح التطبيق هي شاشة البداية (Splash).
    initialLocation: AppRoutes.splash,
    // حارس المصادقة: الشاشات الداخلية تحتاج جلسة دخول حقيقية.
    redirect: (context, state) {
      const publicRoutes = {
        AppRoutes.splash,
        AppRoutes.landing,
        AppRoutes.signIn,
        AppRoutes.createAccount,
        AppRoutes.forgotPassword,
        AppRoutes.resetPassword,
        AppRoutes.designRules,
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
        // أول ما يفتح الموقع وهو مسجل دخوله يفتح على لوحة التحكم،
        // ومسار التعليم قسم يوصله منها أو من الشريط الجانبي.
        // لو فيه دعوة فريق منتظرة، أكمل الانضمام بعد المصادقة.
        final pending = PendingInvite.code;
        if (pending != null && pending.isNotEmpty) {
          return '${AppRoutes.joinTeam}?code=$pending';
        }
        return AppRoutes.dashboard;
      }
      return null;
    },
    // أي مسار غير معروف (404) يعرض صفحة «غير موجود» بدل شاشة خطأ.
    errorBuilder: (context, state) => const NotFoundPage(),
    // --- شاشات صهيب الجاهزة ---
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
      GoRoute(
        path: AppRoutes.designRules,
        pageBuilder: (context, state) =>
            _fadePage(state, const DesignRulesPage()),
      ),
      // شاشات ميرون الثلاث: لوحة التدريب والتحليل وسباق الشبح،
      // وكل واحدة في ملفها داخل مجلد الميزة الخاص بها.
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
        pageBuilder: (context, state) => _fadePage(state, const ProblemsPage()),
      ),
      GoRoute(
        path: AppRoutes.problemStatement,
        pageBuilder: (context, state) => _fadePage(
          state,
          ProblemStatementPage(
            problemCode: state.uri.queryParameters['code'] ?? '1730C',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.workspace,
        pageBuilder: (context, state) => _fadePage(
          state,
          WorkspacePage(
            problemCode: state.uri.queryParameters['code'] ?? '1730C',
          ),
        ),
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
      // مسار التعلم ودرسه: قلب المنتج للمبتدئين، محميان بالمصادقة
      // كباقي الشاشات الداخلية.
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
                : ProgrammingLanguage.fromDb(
                    state.uri.queryParameters['lang']),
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

/// صفحة انتقال بلا حركة جانبية: fade خفيف جدًا فقط، بناء على طلب
/// صهيب إن الانتقال بين الشاشات يبقى فوريًا ومريحًا من غير slide.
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
