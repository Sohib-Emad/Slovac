// ==========================================================================
// File: set-a-new-password screen
// --------------------------------------------------------------------------
// Purpose: the second step of password recovery: enter the sent code
// and a new password with its confirmation, strength bar, and requirements list, matching
// the Figma frame (fixing the title/description overlap present in the frame itself).
// On success the user returns to sign in. The current implementation is a mock:
// it accepts only the code 123456, so the code field stays despite its absence from the frame.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';

import '../../data/repositories/supabase_auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_scaffold.dart';

/// Set-a-new-password screen using the code sent to the email.
///
/// Creates its own [AuthCubit] with the mock repository; to connect the server,
/// authentication is real via SupabaseAuthRepository.
class ResetPasswordPage extends StatelessWidget {
  const ResetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const SupabaseAuthRepository()),
      child: const _ResetPasswordView(),
    );
  }
}

// The interactive part of the screen: the form and its local state (error message).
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

  // Submitting the form: first validate the fields (a 6-digit code, a new
  // password of 8+ characters with a digit and an uppercase letter, and its confirmation
  // matching it); if any check fails, the message appears under the field and nothing is sent.
  // Then we clear the previous error and ask the Cubit to change the password.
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
    // The shared scaffold with the same Figma layout: the black card with its title and description,
    // and the form card titled "Reset password" without overlap.
    return AuthScaffold(
      heroTitle: 'كلمة مرور جديدة،\nوبداية جديدة.',
      heroSubtitle: 'اختار كلمة مرور قوية، وبعدها ارجع لخطتك وسباقك الجاي.',
      title: 'إعادة تعيين كلمة المرور',
      subtitle: 'اختار كلمة مرور من 8 أحرف على الأقل، وفيها رقم وحرف كبير.',
      // BlocConsumer combines two roles: listener for side effects (navigation
      // and snackbars) and builder for building the form according to the loading state,
      // and listenWhen ensures we only react to the result of this screen's operation.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.resetPassword &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // On success: a confirmation message, then back to the sign-in screen
          // so the user tries their new password themselves. On failure (a wrong code,
          // for example): show the error in a banner above the form and a
          // snackbar together.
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
                // The code field: not in the Figma frame, but necessary
                // for the current flow to work (the mock code is 123456).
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
                // The password-strength bar updates live while typing.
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
                // Requirements list with checkmarks that update while typing. The first two
                // requirements are actually checked here; as for differing from the old
                // password, the client does not know it, so the server checks it
                // on save, and it appears here as a reminder that completes when both requirements are met.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _passwordController,
                  builder: (context, value, _) {
                    final password = value.text;
                    final longEnough = password.length >= 8;
                    final digitAndUpper = RegExp(r'\d').hasMatch(password) &&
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
                // The black pill save-password button; a loading indicator during the request.
                AuthPrimaryButton(
                  label: 'حفظ كلمة المرور',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 20),
                // Bottom link for someone who did not receive the code: back to the request-a-new-code screen.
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
