// ==========================================================================
// ملف: شاشة تسجيل الدخول
// --------------------------------------------------------------------------
// الغرض: دخول مستخدم موجود بالبريد وكلمة المرور. عند النجاح ينتقل إلى
// لوحة التحكم، وعند الفشل يظهر الخطأ أعلى النموذج. التنفيذ الحالي
// تجريبي: يفشل فقط إذا كانت كلمة المرور هي wrong.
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

/// شاشة تسجيل الدخول.
///
/// تنشئ [AuthCubit] خاصًا بها مع المستودع التجريبي؛ ولربط الخادم
/// الحقيقي لاحقًا استبدل MockAuthRepository هنا بالتنفيذ الحقيقي فقط.
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const MockAuthRepository()),
      child: const _SignInView(),
    );
  }
}

// الجزء التفاعلي من الشاشة: النموذج وحالته المحلية (رسالة الخطأ).
class _SignInView extends StatefulWidget {
  const _SignInView();

  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // إرسال النموذج: أولًا التحقق من صيغة البريد وأن كلمة المرور 6
  // أحرف فأكثر؛ فإن فشل أي تحقق ظهرت الرسالة تحت الحقل ولم يُرسل
  // شيء. عندها نمسح الخطأ السابق ونطلب تسجيل الدخول من الـ Cubit.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    context.read<AuthCubit>().signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    // الهيكل المشترك لشاشات المصادقة (التميمة والشعار والعنوان وتبويبات
    // التنقل بين تسجيل الدخول وحساب جديد ونسيت كلمة المرور)؛ وقيمة
    // activeRoute تحدّد التبويب المميّز حاليًا في هذه الشاشة.
    return AuthScaffold(
      title: 'تسجيل الدخول',
      subtitle: 'أهلاً بيك تاني في Slovac، كمّل تدريبك من مكان ما وقفت.',
      activeRoute: AppRoutes.signIn,
      // BlocConsumer يجمع دورين: listener للآثار الجانبية (التنقل
      // والرسائل المنبثقة) وbuilder لبناء النموذج حسب حالة التحميل،
      // وlistenWhen يضمن ألا نتفاعل إلا مع نتيجة عملية هذه الشاشة.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.signIn &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // عند النجاح: الانتقال إلى لوحة التحكم بـ go حتى لا يعود
          // المستخدم إلى شاشة تسجيل الدخول بزر الرجوع. وعند الفشل:
          // إظهار الخطأ في شريط أعلى النموذج ورسالة منبثقة معًا.
          if (state.status == AuthStatus.success) {
            context.go(AppRoutes.dashboard);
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
                      // حقلا البريد وكلمة المرور وقاعدتا التحقق الخاصتان بهما.
                      SlovacTextField(
                        label: 'الإيميل',
                        hint: 'you@example.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        icon: Icons.alternate_email_rounded,
                        validator: validateEmail,
                      ),
                      const SizedBox(height: 16),
                      SlovacTextField(
                        label: 'الباسورد',
                        hint: '••••••••',
                        controller: _passwordController,
                        obscure: true,
                        textInputAction: TextInputAction.done,
                        icon: Icons.lock_outline_rounded,
                        validator: validatePassword,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 8),
                      // رابط «نسيت كلمة المرور؟» أسفل الحقول، ويتعطّل
                      // أثناء التحميل حتى لا يغادر المستخدم منتصف الطلب.
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: loading
                              ? null
                              : () => context.go(AppRoutes.forgotPassword),
                          child: const Text('نسيت الباسورد؟'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // زر تسجيل الدخول: يعرض مؤشر تحميل ويتعطّل أثناء الطلب.
                      PrimaryButton(
                        label: 'تسجيل الدخول',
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
              // رابط سفلي لمن لا حساب له بعد: ينقل إلى شاشة إنشاء حساب،
              // إضافة إلى تبويبات التنقل في الأعلى.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'لسه ما عندكش حساب؟',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.subText,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.createAccount),
                    child: const Text('اعمل حساب'),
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
