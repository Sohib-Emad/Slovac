// ==========================================================================
// ملف: شاشة إنشاء حساب جديد
// --------------------------------------------------------------------------
// الغرض: نموذج الاسم والبريد وكلمة المرور وتأكيدها. عند النجاح ينتقل
// المستخدم إلى شاشة البداية (Onboarding)، وعند الفشل يظهر الخطأ أعلى
// النموذج. التنفيذ الحالي تجريبي: يفشل إذا احتوى البريد كلمة taken.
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

/// شاشة إنشاء حساب جديد.
///
/// تنشئ [AuthCubit] خاصًا بها مع المستودع التجريبي؛ ولربط الخادم
/// الحقيقي لاحقًا استبدل MockAuthRepository هنا بالتنفيذ الحقيقي فقط.
class CreateAccountPage extends StatelessWidget {
  const CreateAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const MockAuthRepository()),
      child: const _CreateAccountView(),
    );
  }
}

// الجزء التفاعلي من الشاشة: النموذج وحالته المحلية (رسالة الخطأ).
class _CreateAccountView extends StatefulWidget {
  const _CreateAccountView();

  @override
  State<_CreateAccountView> createState() => _CreateAccountViewState();
}

class _CreateAccountViewState extends State<_CreateAccountView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // إرسال النموذج: أولًا التحقق من كل الحقول (الاسم مطلوب، وصيغة
  // البريد صحيحة، وكلمة المرور 6 أحرف فأكثر، وتطابق التأكيد معها)؛
  // فإن فشل أي تحقق ظهرت الرسالة تحت الحقل ولم يُرسل شيء. عندها
  // نمسح الخطأ السابق ونطلب إنشاء الحساب من الـ Cubit.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    context.read<AuthCubit>().createAccount(
          name: _nameController.text.trim(),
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
      title: 'حساب جديد',
      subtitle: 'اعمل حسابك وابدأ رحلتك في التدريب على مسائل ICPC.',
      activeRoute: AppRoutes.createAccount,
      // BlocConsumer يجمع دورين: listener للآثار الجانبية (التنقل
      // والرسائل المنبثقة) وbuilder لبناء النموذج حسب حالة التحميل،
      // وlistenWhen يضمن ألا نتفاعل إلا مع نتيجة عملية هذه الشاشة.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.createAccount &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // عند النجاح: رسالة ترحيب ثم الانتقال إلى شاشة البداية
          // (Onboarding) لأن الحساب جديد ويحتاج إعدادًا أوليًا، وبـ go
          // حتى لا يعود المستخدم إلى شاشة إنشاء الحساب بزر الرجوع.
          // وعند الفشل: إظهار الخطأ في شريط أعلى النموذج ورسالة
          // منبثقة معًا حتى لا يفوته.
          if (state.status == AuthStatus.success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم إنشاء الحساب، أهلاً بيك في Slovac')),
            );
            context.go(AppRoutes.onboarding);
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
                      // حقول النموذج الأربعة، ولكل حقل قاعدة تحقق خاصة
                      // به (الدوال المشتركة في auth_scaffold.dart).
                      SlovacTextField(
                        label: 'الاسم',
                        hint: 'اسمك الكامل',
                        controller: _nameController,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                        icon: Icons.person_outline_rounded,
                        validator: validateName,
                      ),
                      const SizedBox(height: 16),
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
                        hint: '6 حروف على الأقل',
                        controller: _passwordController,
                        obscure: true,
                        textInputAction: TextInputAction.next,
                        icon: Icons.lock_outline_rounded,
                        validator: validatePassword,
                      ),
                      const SizedBox(height: 16),
                      SlovacTextField(
                        label: 'أكّد الباسورد',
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
                      // زر إنشاء الحساب: يعرض مؤشر تحميل ويتعطّل أثناء الطلب.
                      PrimaryButton(
                        label: 'إنشاء الحساب',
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
              // رابط سفلي لمن لديه حساب أصلًا: ينقل إلى شاشة تسجيل
              // الدخول، إضافة إلى تبويبات التنقل في الأعلى.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'عندك حساب أصلاً؟',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.subText,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.signIn),
                    child: const Text('سجّل دخول'),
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
