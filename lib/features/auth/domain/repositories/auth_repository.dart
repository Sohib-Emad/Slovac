// ==========================================================================
// ملف: واجهة (عقد) عمليات المصادقة
// --------------------------------------------------------------------------
// الغرض: تعريف العمليات الأربع (تسجيل الدخول، إنشاء الحساب، إرسال
// رمز الاستعادة، تعيين كلمة مرور جديدة) دون أي تفاصيل تنفيذ، حتى
// تعتمد الشاشات والـ Cubit على هذه الواجهة فقط ويُستبدل التنفيذ
// التجريبي بالخادم الحقيقي لاحقًا دون لمس أي شاشة.
// ==========================================================================

/// Contract for every authentication operation in Slovac.
///
/// The presentation layer (cubit + pages) only ever talks to this
/// interface, so swapping the mock implementation for a real API client
/// later is a one-line change where the cubit is created.
///
/// شرح بالعربية:
/// هذه الواجهة هي «العقد» بين واجهة المستخدم وطبقة البيانات. التنفيذ
/// الحالي تجريبي (MockAuthRepository)، وعند توفّر الخادم الحقيقي نكتب
/// تنفيذًا جديدًا يطبّق الدوال نفسها بطلبات HTTP، ثم نستبدله في مكان
/// إنشاء الـ Cubit فقط.
abstract class AuthRepository {
  /// Signs an existing user in. Throws [AuthException] on bad credentials.
  /// بالعربية: تسجيل دخول مستخدم موجود؛ يرمي [AuthException] عند خطأ البيانات.
  Future<void> signIn({required String email, required String password});

  /// Creates a new account. Throws [AuthException] if the email is taken.
  /// بالعربية: إنشاء حساب جديد؛ يرمي [AuthException] إذا كان البريد مسجّلًا من قبل.
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
    String? codeforcesHandle,
  });

  /// Sends a password-reset code/link to [email].
  /// بالعربية: إرسال رمز إعادة تعيين كلمة المرور إلى البريد المذكور.
  Future<void> sendPasswordReset({required String email});

  /// Completes a password reset using the [code] sent to the user.
  /// بالعربية: إتمام إعادة التعيين بالرمز المرسل إلى المستخدم وكلمة مرور جديدة.
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  });

  /// بالعربية: تسجيل الخروج وإنهاء الجلسة الحالية.
  Future<void> signOut();

  /// بالعربية: هل توجد جلسة دخول فعّالة الآن؟ يستخدمها حارس الراوتر.
  bool get isSignedIn;
}

/// User-facing authentication failure.
///
/// [message] is already localized (Egyptian Arabic) and safe to show
/// directly in the UI.
///
/// بالعربية: خطأ مصادقة «مفهوم للمستخدم»؛ رسالته عربية جاهزة للعرض
/// كما هي في الشاشة، وأي خطأ آخر غير متوقّع يحوّله الـ Cubit إلى
/// رسالة عامة بدل عرض تفاصيل تقنية.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}
