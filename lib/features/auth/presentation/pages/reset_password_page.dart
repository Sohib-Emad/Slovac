// ==========================================================================
// ملف: شاشة تعيين كلمة مرور جديدة
// --------------------------------------------------------------------------
// الغرض: الخطوة الثانية من استعادة كلمة المرور: إدخال الرمز المرسل
// وكلمة مرور جديدة وتأكيدها. عند النجاح يعود المستخدم إلى تسجيل
// الدخول. التنفيذ الحالي تجريبي: لا يقبل إلا الرمز 123456.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';
import 'package:slovac/core/widgets/bento_card.dart';
import 'package:slovac/core/widgets/buttons.dart';
import 'package:slovac/core/widgets/slovac_text_field.dart';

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
  // مرور جديدة 6 أحرف فأكثر، وتطابق تأكيدها معها)؛ فإن فشل أي تحقق
  // ظهرت الرسالة تحت الحقل ولم يُرسل شيء. عندها نمسح الخطأ السابق
  // ونطلب من الـ Cubit تغيير كلمة المرور.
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
    // الهيكل المشترك لشاشات المصادقة (التميمة والشعار والعنوان وتبويبات
    // التنقل بين تسجيل الدخول وحساب جديد ونسيت كلمة المرور)؛ وقيمة
    // activeRoute تحدّد التبويب المميّز حاليًا في هذه الشاشة.
    return AuthScaffold(
      title: 'باسورد جديد',
      subtitle: 'اكتب الكود اللي وصلك واختار باسورد جديد لحسابك.',
      // No dedicated tab for this page; keep "نسيت الباسورد" highlighted
      // since resetting is the second half of that flow.
      // بالعربية: لا تبويب خاصًا لهذه الشاشة، لذا يبقى تبويب «نسيت
      // كلمة المرور» مميّزًا لأنها النصف الثاني من العملية نفسها.
      activeRoute: AppRoutes.forgotPassword,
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
                content: Text('تم تغيير الباسورد، سجّل دخول بالباسورد الجديد'),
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
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BentoCard(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // شريط الخطأ: يظهر فقط بعد محاولة فاشلة، ويحمل
                      // رسالة المستودع كما هي.
                      if (_errorMessage != null) ...[
                        AuthErrorBanner(message: _errorMessage!),
                        const SizedBox(height: 16),
                      ],
                      // حقول النموذج الثلاثة: الرمز، وكلمة المرور الجديدة،
                      // وتأكيدها، ولكل حقل قاعدة تحقق خاصة به.
                      SlovacTextField(
                        label: 'كود إعادة التعيين',
                        hint: '123456',
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        icon: Icons.pin_outlined,
                        validator: validateResetCode,
                      ),
                      const SizedBox(height: 16),
                      SlovacTextField(
                        label: 'الباسورد الجديد',
                        hint: '6 حروف على الأقل',
                        controller: _passwordController,
                        obscure: true,
                        textInputAction: TextInputAction.next,
                        icon: Icons.lock_outline_rounded,
                        validator: validatePassword,
                      ),
                      const SizedBox(height: 16),
                      SlovacTextField(
                        label: 'أكّد الباسورد الجديد',
                        hint: 'اكتبه تاني',
                        controller: _confirmController,
                        obscure: true,
                        textInputAction: TextInputAction.done,
                        icon: Icons.lock_outline_rounded,
                        validator:
                            confirmPasswordValidator(_passwordController),
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      // زر تغيير كلمة المرور: مؤشر تحميل وتعطيل أثناء الطلب.
                      PrimaryButton(
                        label: 'تغيير الباسورد',
                        icon: Icons.arrow_back_rounded,
                        expanded: true,
                        loading: loading,
                        onPressed: loading ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // رابط سفلي لمن لم يصله الرمز: عودة إلى شاشة طلب رمز جديد.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'الكود ما وصلكش؟',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.subText,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.forgotPassword),
                    child: const Text('ابعت كود جديد'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
