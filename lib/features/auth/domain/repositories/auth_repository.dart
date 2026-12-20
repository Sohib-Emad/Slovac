// ==========================================================================
// File: interface (contract) for the authentication operations
// --------------------------------------------------------------------------
// Purpose: define the four operations (sign in, create account, send
// recovery code, set a new password) without any implementation details, so
// the screens and the Cubit depend only on this interface and the mock
// implementation can later be replaced by the real server without touching any screen.
// ==========================================================================

/// Contract for every authentication operation in Slovac.
///
/// The presentation layer (cubit + pages) only ever talks to this
/// interface, so swapping the mock implementation for a real API client
/// later is a one-line change where the cubit is created.
///
/// Explanation:
/// This interface is the "contract" between the UI and the data layer. The current
/// implementation is a mock (MockAuthRepository); when the real server is available we write
/// a new implementation that applies the same functions with HTTP requests, then swap it in
/// where the Cubit is created only.
abstract class AuthRepository {
  /// Signs an existing user in. Throws [AuthException] on bad credentials.
  /// Sign in an existing user; throws [AuthException] when the credentials are wrong.
  Future<void> signIn({required String email, required String password});

  /// Creates a new account. Throws [AuthException] if the email is taken.
  /// Create a new account; throws [AuthException] if the email is already registered.
  Future<void> createAccount({
    required String name,
    required String email,
    required String password,
    String? codeforcesHandle,
  });

  /// Sends a password-reset code/link to [email].
  /// Send a password-reset code to the given email.
  Future<void> sendPasswordReset({required String email});

  /// Completes a password reset using the [code] sent to the user.
  /// Complete the reset with the code sent to the user and a new password.
  Future<void> resetPassword({
    required String code,
    required String newPassword,
  });

  /// Sign out and end the current session.
  Future<void> signOut();

  /// Is there an active sign-in session right now? Used by the router guard.
  bool get isSignedIn;
}

/// User-facing authentication failure.
///
/// [message] is already localized (Egyptian Arabic) and safe to show
/// directly in the UI.
///
/// A "user-understandable" auth error; its message is Arabic and ready to display
/// as-is on screen, and any other unexpected error is turned by the Cubit into
/// a generic message instead of showing technical details.
class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => 'AuthException: $message';
}
