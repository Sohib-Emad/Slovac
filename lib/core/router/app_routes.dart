// Navigation route constants for all sixteen Slovac screens plus the splash screen.
// Grouping them here prevents hand-typing route strings in screens, so there are
// no silent typos, and any route change happens in exactly one place.

/// Route paths for all 16 screens + splash.
/// All app routes as string constants; always use them instead of typing a
/// route by hand, e.g. context.go(AppRoutes.dashboard).
abstract final class AppRoutes {
  // Sohib's screens: splash, landing, auth, and design rules.
  static const splash = '/';
  static const landing = '/landing';
  static const signIn = '/sign-in';
  static const createAccount = '/create-account';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const designRules = '/design-rules';

  // The rest of the team's screens: all built, and their routes open their real
  // pages; any unknown route shows the "not found" page (404) in the router.
  static const dashboard = '/dashboard';
  static const problems = '/problems';
  static const problemStatement = '/problem-statement';
  static const workspace = '/workspace';
  static const analysis = '/analysis';
  static const race = '/race';
  static const training = '/training';
  static const team = '/team';
  static const joinTeam = '/join';
  static const onboarding = '/onboarding';
  // The graduated learning path from the basics to ICPC, and the single-lesson screen.
  static const learning = '/learning';
  static const lesson = '/lesson';
}
