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

class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _errorMessage;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    context
        .read<AuthCubit>()
        .sendPasswordReset(email: _emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'نسيت الباسورد',
      subtitle: 'اكتب إيميلك وهنبعتلك كود إعادة تعيين الباسورد.',
      activeRoute: AppRoutes.forgotPassword,
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.forgotPassword &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          if (state.status == AuthStatus.success) {
            setState(() => _sent = true);
          } else if (state.status == AuthStatus.failure) {
            setState(() => _errorMessage = state.message);
          }
        },
        builder: (context, state) {
          if (_sent) {
            return _SentCard(email: _emailController.text.trim());
          }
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
                      if (_errorMessage != null) ...[
                        AuthErrorBanner(message: _errorMessage!),
                        const SizedBox(height: 16),
                      ],
                      SlovacTextField(
                        label: 'الإيميل',
                        hint: 'you@example.com',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        icon: Icons.alternate_email_rounded,
                        validator: validateEmail,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'ابعت كود إعادة التعيين',
                        icon: Icons.send_rounded,
                        expanded: true,
                        loading: loading,
                        onPressed: loading ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'افتكرت الباسورد؟',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.subText,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.signIn),
                    child: const Text('ارجع لتسجيل الدخول'),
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

/// Success state: confirms the code was sent and leads to the reset page.
class _SentCard extends StatelessWidget {
  final String email;

  const _SentCard({required this.email});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BentoCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mark_email_read_rounded,
                color: AppColors.onLime,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'ابعتنا كود إعادة التعيين',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: context.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'لو الإيميل $email مسجّل عندنا، هتلاقي كود من 6 أرقام في '
            'الإنبوكس. في النسخة التجريبية الكود هو 123456.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.subText,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'عندي الكود، كمّل',
            icon: Icons.arrow_back_rounded,
            expanded: true,
            onPressed: () => context.push(AppRoutes.resetPassword),
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'ارجع لتسجيل الدخول',
            expanded: true,
            onPressed: () => context.go(AppRoutes.signIn),
          ),
        ],
      ),
    );
  }
}
