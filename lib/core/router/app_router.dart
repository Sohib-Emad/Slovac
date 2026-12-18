// جدول مسارات التنقّل في Slovac باستخدام go_router.
// كل مسار من AppRoutes يقابله هنا بناء الشاشة الخاصة به.

import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/create_account_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/analysis/presentation/pages/analysis_page.dart';
import '../../features/design_rules/presentation/pages/design_rules_page.dart';
import '../../features/team/presentation/pages/team_page.dart';
import '../../features/landing/presentation/pages/landing_page.dart';
import '../../features/not_found/presentation/pages/not_found_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/placeholders/presentation/pages/placeholder_page.dart';
import '../../features/problem_statement/presentation/pages/problem_statement_page.dart';
import '../../features/problems/presentation/pages/problems_page.dart';
import '../../features/race/presentation/pages/race_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/training/presentation/pages/training_page.dart';
import '../../features/workspace/presentation/pages/workspace_page.dart';
import 'app_routes.dart';

/// Single route table mirroring the 16 screens + splash.
/// جدول مسارات واحد يطابق الشاشات الست عشرة إضافة إلى شاشة البداية.
/// شاشات صهيب وعبد الباقي جاهزة، وشاشات ميرون وحنين ما تزال
/// placeholders مؤقتة حتى تجهز فروعهم.
/// ملاحظة: لا توجد حاليًّا إعادة توجيه أو حماية للمسارات (redirect/guard)؛
/// كل مسار يُفتح مباشرة، وستُضاف الحماية عند ربط المصادقة الحقيقية.
abstract final class AppRouter {
  // نسخة واحدة ثابتة من الراوتر يستخدمها التطبيق كله (تُمرَّر في app.dart).
  static final GoRouter router = GoRouter(
    // أول شاشة عند فتح التطبيق هي شاشة البداية (Splash).
    initialLocation: AppRoutes.splash,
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
      // شاشات ميرون وحنين: placeholders مؤقتة تحمل اسم صاحب كل شاشة،
      // وشاشات عبد الباقي الثلاث جاهزة بمساراتها نفسها. عند جاهزية أي
      // شاشة متبقية يُستبدل الـ builder الخاص بها فقط ويبقى المسار كما هو
      // فلا تتأثر أي روابط أو أزرار تنقّل موجودة.
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (context, state) =>
            const PlaceholderPage(title: 'Dashboard', owner: 'ميرون'),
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
