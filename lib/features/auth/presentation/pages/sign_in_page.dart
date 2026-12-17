// ==========================================================================
// ملف: شاشة تسجيل الدخول
// --------------------------------------------------------------------------
// الغرض: دخول مستخدم موجود بالبريد وكلمة المرور، بنفس شكل فريم Figma
// (كارت أسود شمالًا وكارت نموذج أبيض يمينًا). عند النجاح ينتقل إلى
// لوحة التحكم، وعند الفشل يظهر الخطأ أعلى النموذج. التنفيذ الحالي
// تجريبي: يفشل فقط إذا كانت كلمة المرور هي wrong.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';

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
    // الهيكل المشترك بنفس تخطيط Figma: الكارت الأسود بعنوانه ووصفه
    // الخاصين بهذه الشاشة، وكارت النموذج بعنوان «تسجيل الدخول».
    return AuthScaffold(
      heroTitle: 'رجوعك للتدريب\nيبدأ من هنا.',
      heroSubtitle: 'خطتك وسباقاتك وتقرير أدائك مستنيينك زي ما سيبتهم.',
      title: 'تسجيل الدخول',
      subtitle: 'أهلًا بيك تاني في Slovac',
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
                // حقلا البريد وكلمة المرور وقاعدتا التحقق الخاصتان بهما،
                // ويُكتبان من الشمال لليمين لأنهما لاتينيان.
                AuthTextField(
                  label: 'البريد الإلكتروني',
                  hint: 'sohib@example.com',
                  controller: _emailController,
                  latin: true,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: validateEmail,
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'كلمة المرور',
                  hint: '••••••••••',
                  controller: _passwordController,
                  latin: true,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: validatePassword,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                // رابط «نسيت كلمة المرور؟» عريض محاذيًا لليمين أسفل
                // الحقول كما في Figma، ويتعطّل أثناء التحميل حتى لا
                // يغادر المستخدم منتصف الطلب.
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    onTap: loading
                        ? null
                        : () => context.go(AppRoutes.forgotPassword),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        'نسيت كلمة المرور؟',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // زر الدخول الأسود الكبسولة؛ يعرض مؤشر تحميل أثناء الطلب.
                AuthPrimaryButton(
                  label: 'دخول',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 26),
                const AuthDivider(),
                const SizedBox(height: 20),
                // رابط سفلي لمن لا حساب له بعد: ينقل إلى إنشاء حساب.
                AuthFooterLink(
                  question: 'لسه معندكش حساب؟',
                  linkLabel: 'أنشئ حساب',
                  onTap: () => context.go(AppRoutes.createAccount),
                ),
                const SizedBox(height: 26),
                // شارة ICPC Training الليموني أسفل الشمال كما في Figma.
                const Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: IcpcBadge(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
