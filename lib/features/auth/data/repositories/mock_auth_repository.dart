// ==========================================================================
// File: mock implementation of the authentication operations
// --------------------------------------------------------------------------
// Purpose: simulate the auth server while developing the prototype, so the
// sign-in, create-account, and password-recovery screens work end
// to end (loading, success, failure) before a real server exists.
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
/// Explanation:
/// This implementation is entirely fake: it connects to no server and stores no data,
/// and each operation waits about 900 milliseconds to simulate network latency, then applies
/// simple mock rules (documented on each function) to exercise both success and failure.
///
/// How to replace it with the real server later:
/// 1. Create a new class such as ApiAuthRepository that implements the same interface,
///    [AuthRepository], and makes real HTTP requests instead of the fake wait.
/// 2. On error (wrong credentials, email already registered, ...), throw
///    [AuthException] with a ready-to-display Arabic message, as this implementation does.
/// 3. Replace the MockAuthRepository creation in the four auth pages
///    with the new implementation; the screens and the Cubit need no changes.
class MockAuthRepository implements AuthRepository {
  const MockAuthRepository();

  // Fake wait duration simulating a real network request, so the loading state appears.
  static const Duration _latency = Duration(milliseconds: 900);

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(_latency);
    // Form validation already guarantees password length >= 6.
    // Mock rule: only the password "wrong" means sign-in failure,
    // and any other password (6+ characters) always succeeds.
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
    // Mock rule: any email containing the word "taken" fails as if already registered,
    // and any other email succeeds in creating the account.
    if (email.toLowerCase().contains('taken')) {
      throw const AuthException('الإيميل ده مسجّل قبل كده، جرّب تسجّل دخول');
    }
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    await Future<void>.delayed(_latency);
    // MOCK: no email is actually sent. In the demo the reset code is
    // always 123456 (see resetPassword below).
    // This operation always succeeds as long as the email is well-formed (the form checks
    // that before sending), and the fixed mock code is 123456.
  }

  @override
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  }) async {
    await Future<void>.delayed(_latency);
    // Mock rule: only the code 123456 is accepted; any other code fails.
    if (code != '123456') {
      throw const AuthException(
        'الكود مش صح، جرّب 123456 في النسخة التجريبية',
      );
    }
  }

  // The mock implementation keeps no real session; sign-out is an instant success,
  // and the sign-in state is always "signed out" so the router guard does not block
  // the screens in tests and demos.
  @override
  Future<void> signOut() async {}

  @override
  bool get isSignedIn => false;
}
