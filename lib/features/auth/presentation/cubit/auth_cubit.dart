import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

/// Drives all four auth flows (sign in, create account, forgot/reset
/// password). Each page creates its own instance with its own repository,
/// so no DI setup is required.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;

  AuthCubit(this._repository) : super(const AuthState());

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
  }) {
    return _run(
      AuthAction.createAccount,
      () => _repository.createAccount(
        name: name,
        email: email,
        password: password,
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
  void reset() => emit(const AuthState());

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
