/// Contract for every authentication operation in Slovac.
///
/// The presentation layer (cubit + pages) only ever talks to this
/// interface, so swapping the mock implementation for a real API client
/// later is a one-line change where the cubit is created.
abstract class AuthRepository {
  /// Signs an existing user in. Throws [AuthException] on bad credentials.
  Future<void> signIn({required String email, required String password});

  /// Creates a new account. Throws [AuthException] if the email is taken.
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
  });

  /// Sends a password-reset code/link to [email].
  Future<void> sendPasswordReset({required String email});

  /// Completes a password reset using the [code] sent to the user.
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  });
}

/// User-facing authentication failure.
///
/// [message] is already localized (Egyptian Arabic) and safe to show
/// directly in the UI.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}
