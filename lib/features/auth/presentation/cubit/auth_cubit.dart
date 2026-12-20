// ==========================================================================
// File: authentication state manager (AuthCubit)
// --------------------------------------------------------------------------
// Purpose: receive requests from the four screens, execute them through the repository, and emit
// the states (loading, then success or failure) for the screen to react to. The
// Cubit does not know whether the repository is mock or real, and that is intentional.
// ==========================================================================

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

/// Drives all four auth flows (sign in, create account, forgot/reset
/// password). Each page creates its own instance with its own repository,
/// so no DI setup is required.
///
/// Explanation:
/// The Cubit is the "state manager" for the auth screens: it receives the operation request from
/// the screen, calls the repository, then emits the states in order:
/// loading while waiting, then success on success or failure with the error
/// message on failure. Each screen creates its own instance with its repository, so
/// there is no need for dependency-injection (DI) setup in the prototype. When connecting the real
/// server, this class does not change at all; it is enough to pass a real implementation of
/// [AuthRepository] instead of the mock implementation.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(const AuthState());

  // ---------------------------------------------------------------------
  // The four operations: each passes the action type (AuthAction) and the required
  // function to _run, so the screen knows which operation finished and reacts to it.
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
  /// Reset the state to the clean start (initial) with no message.
  void reset() => emit(const AuthState());

  /// The heart of the Cubit: runs any auth operation and emits its states in order.
  ///
  /// First loading (so the screen disables the button and shows a loading indicator), then when
  /// the operation ends: success, or failure with the [AuthException] message
  /// as-is, or a generic message for any unexpected error.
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
      // Unexpected error (network, server, ...): a generic message instead of technical details.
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
