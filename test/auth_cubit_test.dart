// اختبارات وحدة لـ AuthCubit باستخدام مستودع وهمي (MockAuthRepository)،
// حتى نتحقق من منطق تسجيل الدخول وإعادة التعيين دون خادم حقيقي.

import 'package:flutter_test/flutter_test.dart';
import 'package:slovac/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:slovac/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  // تجميع اختبارات المصادقة كلها في مجموعة واحدة لسهولة قراءة النتائج.
  group('AuthCubit with MockAuthRepository', () {
    // ١) كلمة مرور عادية يجب أن تنجح وتصل الحالة إلى success.
    test('sign in succeeds with a normal password', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.signIn(email: 'a@b.com', password: 'secret1');
      expect(cubit.state.status, AuthStatus.success);
      // إغلاق الـ Cubit بعد كل اختبار حتى لا تتسرّب اشتراكات بين الاختبارات.
      await cubit.close();
    });

    // ٢) كلمة المرور التجريبية الخاطئة 'wrong' يجب أن تفشل؛ هذا سلوك مقصود
    // في المستودع الوهمي لمحاكاة ردّ الخادم عند الخطأ.
    test('sign in fails with the demo wrong password', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.signIn(email: 'a@b.com', password: 'wrong');
      expect(cubit.state.status, AuthStatus.failure);
      await cubit.close();
    });

    // ٣) إعادة تعيين كلمة المرور لا تقبل إلا الرمز التجريبي الصحيح.
    test('reset password only accepts the demo code', () async {
      final cubit = AuthCubit(const MockAuthRepository());
      await cubit.resetPassword(code: '000000', newPassword: 'secret1');
      expect(cubit.state.status, AuthStatus.failure);
      // المحاولة الثانية على الـ Cubit نفسه وبالرمز الصحيح يجب أن تنجح،
      // أي أن الفشل السابق لا يمنع إعادة المحاولة.
      await cubit.resetPassword(code: '123456', newPassword: 'secret1');
      expect(cubit.state.status, AuthStatus.success);
      await cubit.close();
    });
  });
}
