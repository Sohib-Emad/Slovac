// ==========================================================================
// ملف: مدير حالة المصادقة (AuthCubit)
// --------------------------------------------------------------------------
// الغرض: استقبال طلبات الشاشات الأربع، وتنفيذها عبر المستودع، وبثّ
// الحالات (تحميل ثم نجاح أو فشل) لتتفاعل الشاشة معها. لا يعرف الـ
// Cubit هل المستودع تجريبي أم حقيقي، وهذا مقصود.
// ==========================================================================

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

/// Drives all four auth flows (sign in, create account, forgot/reset
/// password). Each page creates its own instance with its own repository,
/// so no DI setup is required.
///
/// شرح بالعربية:
/// الـ Cubit هو «مدير الحالة» لشاشات المصادقة: يستقبل طلب العملية من
/// الشاشة، ينادي المستودع (Repository)، ثم يبثّ الحالات بالترتيب:
/// loading أثناء الانتظار، ثم success عند النجاح أو failure مع رسالة
/// الخطأ عند الفشل. كل شاشة تنشئ نسختها الخاصة منه مع مستودعها، لذلك
/// لا حاجة لإعداد حقن تبعيات (DI) في النموذج الأولي. وعند ربط الخادم
/// الحقيقي لا يتغيّر هذا الصنف إطلاقًا؛ يكفي تمرير تنفيذ حقيقي لواجهة
/// [AuthRepository] بدل التنفيذ التجريبي.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(const AuthState());

  // ---------------------------------------------------------------------
  // العمليات الأربع: كل واحدة تمرّر نوع الإجراء (AuthAction) والدالة
  // المطلوبة إلى _run، حتى تعرف الشاشة أي عملية انتهت وتتفاعل معها.
  // ---------------------------------------------------------------------
  Future<void> signIn({required String email, required String password}) {
    return _run(
      AuthAction.signIn,
      () => _repository.signIn(email: email, password: password),
    );
  }

  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
    String? codeforcesHandle,
  }) {
    return _run(
      AuthAction.createAccount,
      () => _repository.createAccount(
        name: name,
        email: email,
        password: password,
        codeforcesHandle: codeforcesHandle,
      ),
    );
  }

  Future<void> sendPasswordReset({required String email}) {
    return _run(
      AuthAction.forgotPassword,
      () => _repository.sendPasswordReset(email: email),
    );
  }

  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) {
    return _run(
      AuthAction.resetPassword,
      () => _repository.resetPassword(code: code, newPassword: newPassword),
    );
  }

  /// Back to a clean slate (e.g. after showing an error).
  /// بالعربية: إعادة الحالة إلى البداية النظيفة (initial) دون أي رسالة.
  void reset() => emit(const AuthState());

  /// قلب الـ Cubit: يشغّل أي عملية مصادقة ويبثّ حالاتها بالترتيب.
  ///
  /// أولًا loading (فتعطّل الشاشة الزر وتظهر مؤشر التحميل)، ثم عند
  /// انتهاء العملية: success، أو failure مع رسالة [AuthException]
  /// كما هي، أو رسالة عامة عند أي خطأ غير متوقّع.
  Future<void> _run(AuthAction action, Future<void> Function() task) async {
    emit(AuthState(status: AuthStatus.loading, action: action));
    try {
      await task();
      emit(AuthState(status: AuthStatus.success, action: action));
    } on AuthException catch (e) {
      emit(
        AuthState(
          status: AuthStatus.failure,
          message: e.message,
          action: action,
        ),
      );
      // خطأ غير متوقّع (شبكة، خادم...): رسالة عامة بدل تفاصيل تقنية.
    } catch (_) {
      emit(
        AuthState(
          status: AuthStatus.failure,
          message: 'حصلت مشكلة، حاول تاني',
          action: action,
        ),
      );
    }
  }
}
