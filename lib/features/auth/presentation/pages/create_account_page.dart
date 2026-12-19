// ==========================================================================
// ملف: شاشة إنشاء حساب جديد
// --------------------------------------------------------------------------
// الغرض: نموذج الاسم الكامل والبريد وهاندل Codeforces وكلمة المرور
// مع شريط قوتها، بنفس شكل فريم Figma. عند النجاح ينتقل المستخدم إلى
// شاشة البداية (Onboarding)، وعند الفشل يظهر الخطأ أعلى النموذج.
// التنفيذ الحالي تجريبي: يفشل إذا احتوى البريد كلمة taken.
// ملحوظة: الهاندل يُتحقق منه شكليًّا هنا، لكن الـ Cubit والمستودع
// الحاليين لا يستقبلانه بعد؛ سيُمرَّر مع بيانات الحساب عند ربط الخادم.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';

import '../../data/repositories/supabase_auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_scaffold.dart';

/// شاشة إنشاء حساب جديد.
///
/// تنشئ [AuthCubit] خاصًا بها مع المستودع التجريبي؛ ولربط الخادم
/// المصادقة حقيقية عبر SupabaseAuthRepository.
class CreateAccountPage extends StatelessWidget {
  const CreateAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const SupabaseAuthRepository()),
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
  final _handleController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _handleController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // إرسال النموذج: أولًا التحقق من كل الحقول (الاسم مطلوب، وصيغة
  // البريد صحيحة، والهاندل بصيغة Codeforces، وكلمة المرور 8 أحرف
  // فأكثر وفيها رقم وحرف كبير)؛ فإن فشل أي تحقق ظهرت الرسالة تحت
  // الحقل ولم يُرسل شيء. عندها نمسح الخطأ السابق ونطلب إنشاء
  // الحساب من الـ Cubit (الهاندل يُمرَّر ليُحفظ في البروفايل).
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    context.read<AuthCubit>().createAccount(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          codeforcesHandle: _handleController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    // الهيكل المشترك بنفس تخطيط Figma: الكارت الأسود بعنوانه ووصفه
    // الخاصين بهذه الشاشة، وكارت النموذج بعنوان «إنشاء حساب».
    return AuthScaffold(
      heroTitle: 'حساب واحد.\nخطة على مقاسك.',
      heroSubtitle: 'حدد مستواك وهاندلك وساعاتك، وأول خطة تدريب تجهز في دقيقة.',
      title: 'إنشاء حساب',
      subtitle: 'ابدأ رحلتك في ICPC مع Slovac',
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
              const SnackBar(
                content: Text('تم إنشاء الحساب، أهلًا بيك في Slovac'),
              ),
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
                // حقول النموذج الأربعة كما في Figma، ولكل حقل قاعدة
                // تحقق خاصة به (الدوال المشتركة في auth_scaffold.dart).
                AuthTextField(
                  label: 'الاسم الكامل',
                  hint: 'صهيب',
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  validator: validateName,
                ),
                const SizedBox(height: 18),
                AuthTextField(
                  label: 'البريد الإلكتروني',
                  hint: 'sohib@example.com',
                  controller: _emailController,
                  latin: true,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: validateEmail,
                ),
                const SizedBox(height: 18),
                AuthTextField(
                  label: 'الهاندل على Codeforces',
                  hint: 'your_handle',
                  controller: _handleController,
                  latin: true,
                  textInputAction: TextInputAction.next,
                  validator: validateHandle,
                ),
                const SizedBox(height: 18),
                AuthTextField(
                  label: 'كلمة المرور',
                  hint: '••••••••••',
                  controller: _passwordController,
                  latin: true,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  validator: validateNewPassword,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                // شريط قوة كلمة المرور يتحدّث لحظيًّا أثناء الكتابة.
                PasswordStrengthBar(controller: _passwordController),
                const SizedBox(height: 22),
                // زر إنشاء الحساب الأسود الكبسولة؛ مؤشر تحميل أثناء الطلب.
                AuthPrimaryButton(
                  label: 'إنشاء الحساب',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 20),
                // رابط سفلي لمن لديه حساب أصلًا: عودة إلى تسجيل الدخول.
                AuthFooterLink(
                  question: 'عندك حساب بالفعل؟',
                  linkLabel: 'تسجيل الدخول',
                  onTap: () => context.go(AppRoutes.signIn),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
