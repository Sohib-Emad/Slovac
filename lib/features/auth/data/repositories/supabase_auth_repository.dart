// Real authentication implementation via Supabase Auth.
//
// Replaces the mock implementation in the four auth screens without any
// change to the screens or the Cubit. Error messages are Arabic and understandable,
// and leak no internal server details.

import 'package:supabase_flutter/supabase_flutter.dart' hide AuthException;

import '../../../../core/supabase/supabase_config.dart';
import '../../domain/repositories/auth_repository.dart';

/// Real authentication: sign in, create account, password recovery, and sign out.
class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository();

  /// The last email for which password recovery was requested in this session; the reset
  /// screen is separate from the "forgot password" screen, and verifying
  /// the code in Supabase needs the email and the code together.
  static String? _resetEmail;

  @override
  bool get isSignedIn => SupabaseConfig.isSignedIn;

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await SupabaseConfig.client.auth
          .signInWithPassword(email: email.trim(), password: password);
    } on AuthApiException catch (error) {
      throw AuthException(_arabicMessage(error));
    } catch (_) {
      throw const AuthException('مش قادرين نوصل للخادم، جرّب تاني');
    }
  }

  @override
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
    String? codeforcesHandle,
  }) async {
    try {
      final response = await SupabaseConfig.client.auth.signUp(
        email: email.trim(),
        password: password,
        // The name and handle go into the user metadata, and the database trigger
        // creates the profile row from them automatically.
        data: {
          'display_name': name.trim(),
          if (codeforcesHandle != null && codeforcesHandle.trim().isNotEmpty)
            'codeforces_handle': codeforcesHandle.trim(),
        },
      );
      // When email confirmation is enabled, no session opens immediately; we tell the user
      // clearly instead of leaving them on an internal screen without a session.
      if (response.session == null) {
        throw const AuthException(
          'اتعمل الحساب، أكّد إيميلك من الرسالة اللي وصلتك وبعدين سجّل دخول',
        );
      }
    } on AuthException {
      rethrow;
    } on AuthApiException catch (error) {
      throw AuthException(_arabicMessage(error));
    } catch (_) {
      throw const AuthException('مش قادرين نوصل للخادم، جرّب تاني');
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    _resetEmail = email.trim();
    try {
      await SupabaseConfig.client.auth.resetPasswordForEmail(email.trim());
    } on AuthApiException catch (error) {
      throw AuthException(_arabicMessage(error));
    } catch (_) {
      throw const AuthException('مش قادرين نوصل للخادم، جرّب تاني');
    }
  }

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) async {
    final email = _resetEmail;
    if (email == null) {
      throw const AuthException(
        'اطلب كود الاستعادة الأول من شاشة «نسيت كلمة المرور»',
      );
    }
    try {
      // Verifying the recovery code opens a temporary session, then we set
      // the new password on the same account.
      await SupabaseConfig.client.auth.verifyOTP(
        email: email,
        token: code.trim(),
        type: OtpType.recovery,
      );
      await SupabaseConfig.client.auth
          .updateUser(UserAttributes(password: newPassword));
    } on AuthApiException catch (error) {
      throw AuthException(_arabicMessage(error));
    } catch (_) {
      throw const AuthException('مش قادرين نوصل للخادم، جرّب تاني');
    }
  }

  @override
  Future<void> signOut() async {
    if (!SupabaseConfig.isReady) return;
    await SupabaseConfig.client.auth.signOut();
  }

  /// Translates known Supabase errors into Arabic messages that are safe to display.
  String _arabicMessage(AuthApiException error) {
    final message = error.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'الإيميل أو الباسورد مش صح';
    }
    if (message.contains('already registered') ||
        message.contains('already exists')) {
      return 'الإيميل ده مسجّل قبل كده، جرّب تسجّل دخول';
    }
    if (message.contains('email not confirmed')) {
      return 'أكّد إيميلك الأول من الرسالة اللي وصلتك';
    }
    if (message.contains('password') && message.contains('at least')) {
      return 'كلمة المرور قصيرة، خليها 8 أحرف على الأقل';
    }
    if (message.contains('token') || message.contains('otp')) {
      return 'الكود مش صح أو انتهت صلاحيته، اطلب كود جديد';
    }
    if (message.contains('rate limit') || error.statusCode == '429') {
      return 'محاولات كتير في وقت قصير، استنى شوية وجرّب تاني';
    }
    return 'حصلت مشكلة، حاول تاني';
  }
}
