import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:slovac/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  group('AuthCubit with MockAuthRepository', () {
    test('sign in succeeds with a normal password', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.signIn(email: 'a@b.com', password: 'secret1');
      expect(cubit.state.status, AuthStatus.success);
      await cubit.close();
    });

    test('sign in fails with the demo wrong password', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.signIn(email: 'a@b.com', password: 'wrong');
      expect(cubit.state.status, AuthStatus.failure);
      await cubit.close();
    });

    test('reset password only accepts the demo code', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.resetPassword(code: '000000', newPassword: 'secret1');
      expect(cubit.state.status, AuthStatus.failure);
      await cubit.resetPassword(code: '123456', newPassword: 'secret1');
      expect(cubit.state.status, AuthStatus.success);
      await cubit.close();
    });
  });
}
