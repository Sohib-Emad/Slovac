// ==========================================================================
// ملف: شاشة نسيت كلمة المرور
// --------------------------------------------------------------------------
// الغرض: الخطوة الأولى من استعادة كلمة المرور: إدخال البريد لطلب
// رابط/رمز إعادة التعيين، بنفس شكل فريم Figma (دائرة «؟» الليموني
// وكارت التنبيه الرمادي بعلامة الصح اللافندر)، ثم بطاقة تأكيد تقود
// إلى شاشة تعيين كلمة مرور جديدة. التنفيذ الحالي تجريبي: لا يُرسل
// بريد فعلي، والرمز الثابت هو 123456.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';

import '../../data/repositories/mock_auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_scaffold.dart';

/// شاشة نسيت كلمة المرور (طلب رمز إعادة التعيين).
///
/// تنشئ [AuthCubit] خاصًا بها مع المستودع التجريبي؛ ولربط الخادم
/// الحقيقي لاحقًا استبدل MockAuthRepository هنا بالتنفيذ الحقيقي فقط.
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const MockAuthRepository()),
      child: const _ForgotPasswordView(),
    );
  }
}

// الجزء التفاعلي من الشاشة: النموذج وحالته المحلية.
class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _errorMessage;
  // تصبح true بعد نجاح الإرسال، فتتبدّل الشاشة إلى بطاقة التأكيد.
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // إرسال النموذج: التحقق أولًا من صيغة البريد؛ فإن صحّت مسحنا
  // الخطأ السابق وطلبنا من الـ Cubit إرسال رمز إعادة التعيين.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    context.read<AuthCubit>().sendPasswordReset(
      email: _emailController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // الهيكل المشترك بنفس تخطيط Figma: الكارت الأسود بعنوانه ووصفه،
    // وكارت النموذج تعلوه دائرة «؟» الليموني.
    return AuthScaffold(
      heroTitle: 'نسيت كلمة المرور؟\nولا يهمك.',
      heroSubtitle:
          'هنبعتلك رابط إعادة تعيين على بريدك، وتكمل تدريبك من مكانك.',
      title: 'نسيت كلمة المرور؟',
      subtitle: 'اكتب بريدك الإلكتروني وهنبعتلك رابط إعادة التعيين.',
      headerBadge: Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          color: AppColors.lime,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '؟',
            style: GoogleFonts.cairo(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1,
              color: AppColors.onLime,
            ),
          ),
        ),
      ),
      // BlocConsumer يجمع دورين: listener للآثار الجانبية (التنقل
      // والرسائل المنبثقة) وbuilder لبناء النموذج حسب حالة التحميل،
      // وlistenWhen يضمن ألا نتفاعل إلا مع نتيجة عملية هذه الشاشة.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.forgotPassword &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // عند النجاح لا ننتقل فورًا؛ نبدّل الشاشة إلى بطاقة تأكيد
          // تخبر المستخدم أن الرمز في طريقه إلى بريده. وعند الفشل
          // يظهر الخطأ في شريط أعلى النموذج.
          if (state.status == AuthStatus.success) {
            setState(() => _sent = true);
          } else if (state.status == AuthStatus.failure) {
            setState(() => _errorMessage = state.message);
          }
        },
        builder: (context, state) {
          // بعد الإرسال الناجح نعرض بطاقة التأكيد بدل النموذج.
          if (_sent) {
            return _SentCard(email: _emailController.text.trim());
          }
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
                // حقل البريد وحده، بقاعدة التحقق المشتركة من صيغته.
                AuthTextField(
                  label: 'البريد الإلكتروني',
                  hint: 'sohib@example.com',
                  controller: _emailController,
                  latin: true,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: validateEmail,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                // زر طلب الرابط الأسود الكبسولة؛ مؤشر تحميل أثناء الطلب.
                AuthPrimaryButton(
                  label: 'ابعت رابط إعادة التعيين',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 22),
                // كارت التنبيه الرمادي الفاتح بعلامة الصح اللافندر
                // كما في Figma: لا نكشف هل البريد مسجّل أم لا.
                const _InfoCard(
                  text: 'لو البريد مسجل عندنا، الرابط في الطريق إليك.',
                ),
                const SizedBox(height: 20),
                // رابط سفلي لمن تذكّر كلمة مروره: عودة إلى تسجيل الدخول.
                AuthFooterLink(
                  question: 'افتكرت كلمة المرور؟',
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

/// كارت تنبيه رمادي فاتح بحواف دائرية: علامة صح داخل دائرة لافندر
/// وبجانبها نص التنبيه، كما في فريم Figma.
class _InfoCard extends StatelessWidget {
  final String text;

  const _InfoCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: context.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.lavender,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 20,
              color: AppColors.onLime,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.6,
                fontWeight: FontWeight.w600,
                color: context.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Success state: confirms the code was sent and leads to the reset page.
/// بالعربية: محتوى ما بعد الإرسال داخل كارت النموذج نفسه؛ يؤكّد أن
/// الرمز أُرسل (في النسخة التجريبية هو 123456 دائمًا) ويقود المستخدم
/// إلى شاشة تعيين كلمة مرور جديدة.
class _SentCard extends StatelessWidget {
  final String email;

  const _SentCard({required this.email});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoCard(
          text:
              'لو البريد $email مسجّل عندنا، هتلاقي كود من 6 أرقام في '
              'الإنبوكس. في النسخة التجريبية الكود هو 123456.',
        ),
        const SizedBox(height: 24),
        // الانتقال إلى شاشة إعادة التعيين بـ push (تكديس فوق الحالية)
        // حتى يستطيع المستخدم الرجوع إلى هذه البطاقة إن احتاج.
        AuthPrimaryButton(
          label: 'عندي الكود، كمّل',
          onPressed: () => context.push(AppRoutes.resetPassword),
        ),
        const SizedBox(height: 20),
        AuthFooterLink(
          question: 'افتكرت كلمة المرور؟',
          linkLabel: 'تسجيل الدخول',
          onTap: () => context.go(AppRoutes.signIn),
        ),
      ],
    );
  }
}
