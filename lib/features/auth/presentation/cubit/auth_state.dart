part of 'auth_cubit.dart';

enum AuthStatus { initial, loading, success, failure }

/// Which auth operation a state belongs to, so pages can react only to
/// the action they triggered.
enum AuthAction { signIn, createAccount, forgotPassword, resetPassword }

class AuthState extends Equatable {
  final AuthStatus status;
  final String? message;
  final AuthAction? action;

  const AuthState({
    this.status = AuthStatus.initial,
    this.message,
    this.action,
  });

  bool get isLoading => status == AuthStatus.loading;

  @override
  List<Object?> get props => [status, message, action];
}
