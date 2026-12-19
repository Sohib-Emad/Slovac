// ==========================================================================
// ملف: تنفيذ تجريبي (Mock) لعمليات المصادقة
// --------------------------------------------------------------------------
// الغرض: محاكاة خادم المصادقة أثناء تطوير النموذج الأولي، حتى تعمل
// شاشات تسجيل الدخول وإنشاء الحساب واستعادة كلمة المرور من البداية
// إلى النهاية (تحميل، نجاح، فشل) دون وجود خادم حقيقي بعد.
// ==========================================================================

import '../../domain/repositories/auth_repository.dart';

/// MOCK implementation of [AuthRepository] for the prototype.
///
/// There is no backend yet: every call just waits ~900ms to simulate a
/// network round-trip, then applies simple demo rules so the UI flows
/// (loading / success / failure) can be exercised end to end.
///
/// Demo rules:
/// - signIn fails when the password is exactly `wrong`.
/// - createAccount fails when the email contains `taken`
///   (e.g. `taken@slovac.app`).
/// - sendPasswordReset always succeeds for a valid email; the demo
///   reset code is `123456`.
/// - resetPassword only accepts the code `123456`.
///
/// TODO: replace with a real API implementation of [AuthRepository]
/// (same interface, real HTTP calls) once the backend exists.
///
/// شرح بالعربية:
/// هذا التنفيذ «وهمي» بالكامل: لا يتصل بأي خادم ولا يحفظ أي بيانات،
/// وكل عملية تنتظر نحو 900 مللي ثانية لمحاكاة زمن الشبكة، ثم تطبّق
/// قواعد تجريبية بسيطة (موضّحة عند كل دالة) لتجربة حالتي النجاح والفشل.
///
/// كيفية الاستبدال بالخادم الحقيقي لاحقًا:
/// 1. أنشئ صنفًا جديدًا مثل ApiAuthRepository ينفّذ الواجهة نفسها
///    [AuthRepository] ويجري طلبات HTTP حقيقية بدل الانتظار الوهمي.
/// 2. عند الخطأ (بيانات خاطئة، بريد مسجّل من قبل...) ارمِ
///    [AuthException] برسالة عربية جاهزة للعرض، كما يفعل هذا التنفيذ.
/// 3. استبدل إنشاء MockAuthRepository في صفحات المصادقة الأربع
///    بالتنفيذ الجديد؛ لن تحتاج الشاشات ولا الـ Cubit إلى أي تعديل.
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  // مدة الانتظار الوهمية لمحاكاة طلب شبكة حقيقي، حتى تظهر حالة التحميل.
  static const Duration _latency = Duration(milliseconds: 900);

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(_latency);
    // Form validation already guarantees password length >= 6.
    // قاعدة تجريبية: كلمة المرور «wrong» وحدها تعني فشل تسجيل الدخول،
    // وأي كلمة مرور أخرى (6 أحرف فأكثر) تنجح دائمًا.
    if (password == 'wrong') {
      throw const AuthException('الإيميل أو الباسورد مش صح');
    }
  }

  @override
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
    String? codeforcesHandle,
  }) async {
    await Future<void>.delayed(_latency);
    // قاعدة تجريبية: أي بريد يحتوي كلمة «taken» يفشل وكأنه مسجّل من قبل،
    // وأي بريد آخر ينجح في إنشاء الحساب.
    if (email.toLowerCase().contains('taken')) {
      throw const AuthException('الإيميل ده مسجّل قبل كده، جرّب تسجّل دخول');
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(_latency);
    // MOCK: no email is actually sent. In the demo the reset code is
    // always 123456 (see resetPassword below).
    // تنجح هذه العملية دائمًا ما دام البريد صحيح الصيغة (تحقّق النموذج
    // من ذلك قبل الإرسال)، والرمز التجريبي الثابت هو 123456.
  }

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(_latency);
    // قاعدة تجريبية: لا يُقبل إلا الرمز 123456، وأي رمز آخر يفشل.
    if (code != '123456') {
      throw const AuthException(
        'الكود مش صح، جرّب 123456 في النسخة التجريبية',
      );
    }
  }

  // التنفيذ التجريبي لا يحتفظ بجلسة حقيقية؛ الخروج نجاح فوري،
  // وحالة الدخول دائمًا «غير مسجّل» حتى لا يحجب حارس الراوتر
  // الشاشات في التيستات والعروض التجريبية.
  @override
  Future<void> signOut() async {}

  @override
  bool get isSignedIn => false;
}
