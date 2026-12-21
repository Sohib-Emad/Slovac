// ==========================================================================
// File: create-new-account screen
// --------------------------------------------------------------------------
// Purpose: a form for full name, email, Codeforces handle, and password
// with its strength bar, matching the Figma frame. On success the user moves to
// the onboarding screen, and on failure the error appears above the form.
// The current implementation is a mock: it fails if the email contains the word taken.
// Note: the handle is format-checked here, but the current Cubit and repository
// do not receive it yet; it will be passed with the account data when the server is connected.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';

import '../../data/repositories/supabase_auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_scaffold.dart';

/// Create-new-account screen.
///
/// Creates its own [AuthCubit] with the mock repository; to connect the server,
/// authentication is real via SupabaseAuthRepository.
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

// The interactive part of the screen: the form and its local state (error message).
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

  // Submitting the form: first validate every field (name required, email
  // format valid, handle in Codeforces format, and password 8+ characters
  // with a digit and an uppercase letter); if any check fails, the message appears under
  // the field and nothing is sent. Then we clear the previous error and ask the
  // Cubit to create the account (the handle is passed to be saved in the profile).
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
    // The shared scaffold with the same Figma layout: the black card with this screen's own
    // title and description, and the form card titled "Create account".
    return AuthScaffold(
      heroTitle: 'حساب واحد.\nخطة على مقاسك.',
      heroSubtitle: 'حدد مستواك وهاندلك وساعاتك، وأول خطة تدريب تجهز في دقيقة.',
      title: 'إنشاء حساب',
      subtitle: 'ابدأ رحلتك في ICPC مع Slovac',
      // BlocConsumer combines two roles: listener for side effects (navigation
      // and snackbars) and builder for building the form according to the loading state,
      // and listenWhen ensures we only react to the result of this screen's operation.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.createAccount &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // On success: a welcome message, then move to the onboarding
          // screen because the account is new and needs initial setup, using go
          // so the user cannot return to the create-account screen with the back button.
          // On failure: show the error in a banner above the form and a message
          // snackbar together so they do not miss it.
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
          // While loading, the submit button is disabled so the operation is not sent twice.
          final loading = state.isLoading;
          return Form(
            key: _formKey,
            // Editing any field clears the previous failure banner, so
            // it never stays on screen after the user fixes the input.
            onChanged: () {
              if (_errorMessage != null) {
                setState(() => _errorMessage = null);
              }
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Error banner: appears only after a failed attempt, and carries
                // the repository message as-is.
                if (_errorMessage != null) ...[
                  AuthErrorBanner(message: _errorMessage!),
                  const SizedBox(height: 18),
                ],
                // The four form fields as in Figma, each with its own validation
                // rule (the shared functions in auth_scaffold.dart).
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
                // The password-strength bar updates live while typing.
                PasswordStrengthBar(controller: _passwordController),
                const SizedBox(height: 22),
                // The black pill create-account button; a loading indicator during the request.
                AuthPrimaryButton(
                  label: 'إنشاء الحساب',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 20),
                // Bottom link for someone who already has an account: back to sign in.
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
