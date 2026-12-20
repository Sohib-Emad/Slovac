// Unit tests for AuthCubit using a mock repository (MockAuthRepository),
// so we can verify the sign-in and reset logic without a real server.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:slovac/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  // Group all the auth tests together so the results are easy to read.
  group('AuthCubit with MockAuthRepository', () {
    // 1) A normal password should succeed and reach the success state.
    test('sign in succeeds with a normal password', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.signIn(email: 'a@b.com', password: 'secret1');
      expect(cubit.state.status, AuthStatus.success);
      // Close the Cubit after each test so subscriptions do not leak between tests.
      await cubit.close();
    });

    // 2) The wrong mock password 'wrong' should fail; this is intended
    // behavior in the mock repository to simulate the server's error response.
    test('sign in fails with the demo wrong password', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.signIn(email: 'a@b.com', password: 'wrong');
      expect(cubit.state.status, AuthStatus.failure);
      await cubit.close();
    });

    // 3) Password reset accepts only the correct mock code.
    test('reset password only accepts the demo code', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.resetPassword(code: '000000', newPassword: 'secret1');
      expect(cubit.state.status, AuthStatus.failure);
      // A second attempt on the same Cubit with the correct code should
      // succeed, i.e. the earlier failure does not block retrying.
      await cubit.resetPassword(code: '123456', newPassword: 'secret1');
      expect(cubit.state.status, AuthStatus.success);
      await cubit.close();
    });
  });
}
