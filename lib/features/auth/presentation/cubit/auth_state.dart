// ==========================================================================
// File: authentication state (AuthState)
// --------------------------------------------------------------------------
// Purpose: define the shape of the state the Cubit emits and the screens listen to:
// the operation phase, the error message if any, and the operation type itself. This
// file is part of the Cubit file (part of), not a standalone library.
// ==========================================================================

part of 'auth_cubit.dart';

/// Phase of the current auth operation:
/// initial before any attempt, loading while running, success on
/// success, and failure on failure (accompanied by the error message).
enum AuthStatus { initial, loading, success, failure }

/// Which auth operation a state belongs to, so pages can react only to
/// the action they triggered.
/// The type of operation the state belongs to, so a screen does not react to
/// the result of an operation it did not request.
enum AuthAction { signIn, createAccount, forgotPassword, resetPassword }

/// A snapshot of the auth state that the screens listen to.
///
/// Combines three things: [status] the operation phase, [message] the error message
/// on failure, and [action] the operation this state belongs to. Extends
/// Equatable so BLoC compares states by value and does not rebuild unnecessarily.
class AuthState extends Equatable {
  final AuthStatus status;
  final String? message;
  final AuthAction? action;

  const AuthState({
    this.status = AuthStatus.initial,
    this.message,
    this.action,
  });

  /// Convenient shortcut for screens: is an operation running now? (e.g. to disable the button)
  bool get isLoading => status == AuthStatus.loading;

  @override
  // The fields states are compared by to determine equality between them.
  List<Object?> get props => [status, message, action];
}
