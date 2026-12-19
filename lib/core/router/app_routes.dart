// ثوابت مسارات التنقّل لكل شاشات Slovac الست عشرة إضافة إلى شاشة البداية.
// تجميعها هنا يمنع كتابة نصوص المسارات يدويًّا في الشاشات، فلا تحدث أخطاء
// إملائية صامتة، وأي تعديل في مسار يتمّ في مكان واحد فقط.

/// Route paths for all 16 screens + splash.
/// كل مسارات التطبيق كثوابت نصية؛ استخدمها دائمًا بدل كتابة المسار يدويًّا،
/// مثل: context.go(AppRoutes.dashboard).
abstract final class AppRoutes {
  // شاشات صهيب: البداية، صفحة الهبوط، المصادقة، وقواعد التصميم.
  static const splash = '/';
  static const landing = '/landing';
  static const signIn = '/sign-in';
  static const createAccount = '/create-account';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const designRules = '/design-rules';

  // شاشات باقي الفريق: كلها مبنية ومساراتها تفتح صفحاتها الحقيقية،
  // وأي مسار غير معروف يعرض صفحة «غير موجود» (404) في الراوتر.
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
  // مسار التعلم المتدرج من الأساسيات إلى ICPC وشاشة الدرس الواحد.
  static const learning = '/learning';
  static const lesson = '/lesson';
}
