// ==========================================================================
// ملف: شاشة تعيين كلمة مرور جديدة
// --------------------------------------------------------------------------
// الغرض: الخطوة الثانية من استعادة كلمة المرور: إدخال الرمز المرسل
// وكلمة مرور جديدة وتأكيدها مع شريط القوة وقائمة الشروط، بنفس شكل
// فريم Figma (مع إصلاح تداخل العنوان والوصف الموجود في الفريم نفسه).
// عند النجاح يعود المستخدم إلى تسجيل الدخول. التنفيذ الحالي تجريبي:
// لا يقبل إلا الرمز 123456، لذلك يبقى حقل الكود رغم غيابه عن الفريم.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';

import '../../data/repositories/mock_auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_scaffold.dart';

/// شاشة تعيين كلمة مرور جديدة بالرمز المرسل إلى البريد.
///
/// تنشئ [AuthCubit] خاصًا بها مع المستودع التجريبي؛ ولربط الخادم
/// الحقيقي لاحقًا استبدل MockAuthRepository هنا بالتنفيذ الحقيقي فقط.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const MockAuthRepository()),
      child: const _ResetPasswordView(),
    );
  }
}

// الجزء التفاعلي من الشاشة: النموذج وحالته المحلية (رسالة الخطأ).
class _ResetPasswordView extends StatefulWidget {
  const _ResetPasswordView();

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // إرسال النموذج: أولًا التحقق من الحقول (رمز من 6 أرقام، وكلمة
  // مرور جديدة 8 أحرف فأكثر وفيها رقم وحرف كبير، وتطابق تأكيدها
  // معها)؛ فإن فشل أي تحقق ظهرت الرسالة تحت الحقل ولم يُرسل شيء.
  // عندها نمسح الخطأ السابق ونطلب من الـ Cubit تغيير كلمة المرور.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    context.read<AuthCubit>().resetPassword(
      code: _codeController.text.trim(),
      newPassword: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    // الهيكل المشترك بنفس تخطيط Figma: الكارت الأسود بعنوانه ووصفه،
    // وكارت النموذج بعنوان «إعادة تعيين كلمة المرور» دون تداخل.
    return AuthScaffold(
      heroTitle: 'كلمة مرور جديدة،\nوبداية جديدة.',
      heroSubtitle: 'اختار كلمة مرور قوية، وبعدها ارجع لخطتك وسباقك الجاي.',
      title: 'إعادة تعيين كلمة المرور',
      subtitle: 'اختار كلمة مرور من 8 أحرف على الأقل، وفيها رقم وحرف كبير.',
      // BlocConsumer يجمع دورين: listener للآثار الجانبية (التنقل
      // والرسائل المنبثقة) وbuilder لبناء النموذج حسب حالة التحميل،
      // وlistenWhen يضمن ألا نتفاعل إلا مع نتيجة عملية هذه الشاشة.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.resetPassword &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // عند النجاح: رسالة تأكيد ثم العودة إلى شاشة تسجيل الدخول
          // ليجرّب المستخدم كلمة مروره الجديدة بنفسه. وعند الفشل (رمز
          // خاطئ مثلًا): إظهار الخطأ في شريط أعلى النموذج ورسالة
          // منبثقة معًا.
          if (state.status == AuthStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'تم تغيير كلمة المرور، سجّل دخول بكلمة المرور الجديدة',
                ),
              ),
            );
            context.go(AppRoutes.signIn);
          } else if (state.status == AuthStatus.failure) {
            setState(() => _errorMessage = state.message);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'حصلت مشكلة، حاول تاني')),
            );
          }
        },
        builder: (context, state) {
          // أثناء التحميل يُعطَّل زر الإرسال حتى لا تُرسل العملية مرتين.
          final loading = state.isLoading;
          return Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // شريط الخطأ: يظهر فقط بعد محاولة فاشلة، ويحمل
                // رسالة المستودع كما هي.
                if (_errorMessage != null) ...[
                  AuthErrorBanner(message: _errorMessage!),
                  const SizedBox(height: 18),
                ],
                // حقل الكود: غير موجود في فريم Figma، لكنه ضروري
                // لعمل التدفق الحالي (الرمز التجريبي 123456).
                AuthTextField(
                  label: 'كود إعادة التعيين',
                  hint: '123456',
                  controller: _codeController,
                  latin: true,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: validateResetCode,
                ),
                const SizedBox(height: 18),
                AuthTextField(
                  label: 'كلمة المرور الجديدة',
                  hint: '••••••••••',
                  controller: _passwordController,
                  latin: true,
                  obscure: true,
                  textInputAction: TextInputAction.next,
                  validator: validateNewPassword,
                ),
                const SizedBox(height: 16),
                // شريط قوة كلمة المرور يتحدّث لحظيًّا أثناء الكتابة.
                PasswordStrengthBar(controller: _passwordController),
                const SizedBox(height: 18),
                AuthTextField(
                  label: 'تأكيد كلمة المرور',
                  hint: '••••••••••',
                  controller: _confirmController,
                  latin: true,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: confirmPasswordValidator(_passwordController),
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 20),
                // قائمة الشروط بعلامات صح تتحدّث مع الكتابة. الشرطان
                // الأولان يُفحصان فعليًّا هنا؛ أما اختلافها عن كلمة
                // المرور القديمة فلا يعرفه العميل، فيتحقق منه الخادم
                // عند الحفظ، ويظهر هنا كمذكّرة تكتمل باكتمال الشرطين.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _passwordController,
                  builder: (context, value, _) {
                    final password = value.text;
                    final longEnough = password.length >= 8;
                    final digitAndUpper =
                        RegExp(r'\d').hasMatch(password) &&
                        RegExp(r'[A-Z]').hasMatch(password);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PasswordRequirement(
                          label: '8 أحرف أو أكثر',
                          met: longEnough,
                        ),
                        const SizedBox(height: 8),
                        PasswordRequirement(
                          label: 'رقم وحرف كبير',
                          met: digitAndUpper,
                        ),
                        const SizedBox(height: 8),
                        PasswordRequirement(
                          label: 'مختلفة عن كلمة المرور القديمة',
                          met: longEnough && digitAndUpper,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                // زر حفظ كلمة المرور الأسود الكبسولة؛ مؤشر تحميل أثناء الطلب.
                AuthPrimaryButton(
                  label: 'حفظ كلمة المرور',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 20),
                // رابط سفلي لمن لم يصله الرمز: عودة إلى شاشة طلب رمز جديد.
                AuthFooterLink(
                  question: 'الكود ما وصلكش؟',
                  linkLabel: 'ابعت كود جديد',
                  onTap: () => context.go(AppRoutes.forgotPassword),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
