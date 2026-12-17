// ==========================================================================
// ملف: حالة المصادقة (AuthState)
// --------------------------------------------------------------------------
// الغرض: تعريف شكل الحالة التي يبثّها الـ Cubit وتستمع لها الشاشات:
// مرحلة العملية، ورسالة الخطأ إن وجدت، ونوع العملية نفسها. هذا
// الملف جزء من ملف الـ Cubit (part of) وليس مكتبة مستقلة.
// ==========================================================================

part of 'auth_cubit.dart';

/// مرحلة عملية المصادقة الحالية:
/// initial قبل أي محاولة، وloading أثناء التنفيذ، وsuccess عند
/// النجاح، وfailure عند الفشل (وتصاحبها رسالة الخطأ).
enum AuthStatus { initial, loading, success, failure }

/// Which auth operation a state belongs to, so pages can react only to
/// the action they triggered.
/// بالعربية: نوع العملية التي تخصّها الحالة، حتى لا تتفاعل شاشة مع
/// نتيجة عملية لم تطلبها هي.
enum AuthAction { signIn, createAccount, forgotPassword, resetPassword }

/// لقطة حالة المصادقة التي تستمع لها الشاشات.
///
/// تجمع ثلاثة أشياء: [status] مرحلة العملية، و[message] رسالة الخطأ
/// عند الفشل، و[action] العملية التي تخصّها هذه الحالة. ترث من
/// Equatable حتى يقارن BLoC الحالات بقيمها ولا يعيد البناء دون داعٍ.
class AuthState extends Equatable {
  final AuthStatus status;
  final String? message;
  final AuthAction? action;

  const AuthState({
    this.status = AuthStatus.initial,
    this.message,
    this.action,
  });

  /// اختصار مريح للشاشات: هل العملية جارية الآن؟ (لتعطيل الزر مثلًا)
  bool get isLoading => status == AuthStatus.loading;

  @override
  // الحقول التي تُقارن بها الحالات لتحديد التساوي بينها.
  List<Object?> get props => [status, message, action];
}
