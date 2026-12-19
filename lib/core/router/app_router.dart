// جدول مسارات التنقّل في Slovac باستخدام go_router.
// كل مسار من AppRoutes يقابله هنا بناء الشاشة الخاصة به.

import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/create_account_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/analysis/presentation/pages/analysis_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/design_rules/presentation/pages/design_rules_page.dart';
import '../../features/team/presentation/pages/team_page.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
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
      };
      if (!SupabaseConfig.isReady) return null;
      final signedIn = SupabaseConfig.isSignedIn;
      final location = state.matchedLocation;
      if (!signedIn && !publicRoutes.contains(location)) {
        return AppRoutes.signIn;
      }
      if (signedIn &&
          (location == AppRoutes.signIn ||
              location == AppRoutes.createAccount)) {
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
      // شاشات ميرون الثلاث: لوحة التدريب والتحليل وسباق الشبح،
      // وكل واحدة في ملفها داخل مجلد الميزة الخاص بها.
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.analysis,
        builder: (context, state) => const AnalysisPage(),
      ),
      GoRoute(
        path: AppRoutes.race,
        builder: (context, state) => const RacePage(),
      ),
      GoRoute(
        path: AppRoutes.problems,
        builder: (context, state) => const ProblemsPage(),
      ),
      GoRoute(
        path: AppRoutes.problemStatement,
        builder: (context, state) => const ProblemStatementPage(),
      ),
      GoRoute(
        path: AppRoutes.workspace,
        builder: (context, state) => const WorkspacePage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.training,
        builder: (context, state) => const TrainingPage(),
      ),
      GoRoute(
        path: AppRoutes.team,
        builder: (context, state) => const TeamPage(),
      ),
    ],
  );
}
