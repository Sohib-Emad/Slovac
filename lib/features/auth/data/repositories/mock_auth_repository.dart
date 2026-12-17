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
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  static const Duration _latency = Duration(milliseconds: 900);

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(_latency);
    // Form validation already guarantees password length >= 6.
    if (password == 'wrong') {
      throw const AuthException('الإيميل أو الباسورد مش صح');
    }
  }

  @override
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    if (email.toLowerCase().contains('taken')) {
      throw const AuthException('الإيميل ده مسجّل قبل كده، جرّب تسجّل دخول');
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(_latency);
    // MOCK: no email is actually sent. In the demo the reset code is
    // always 123456 (see resetPassword below).
  }

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(_latency);
    if (code != '123456') {
      throw const AuthException(
        'الكود مش صح، جرّب 123456 في النسخة التجريبية',
      );
    }
  }
}
