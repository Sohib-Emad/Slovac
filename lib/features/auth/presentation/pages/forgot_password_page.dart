// ==========================================================================
// File: forgot-password screen
// --------------------------------------------------------------------------
// Purpose: the first step of password recovery: enter the email to request
// a reset link/code, matching the Figma frame (the lime "?" circle
// and the gray notice card with the lavender checkmark), then a confirmation card leads
// to the set-a-new-password screen. The current implementation is a mock: no real
// email is sent, and the fixed code is 123456.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:slovac/core/router/app_routes.dart';
import 'package:slovac/core/theme/app_colors.dart';

import '../../data/repositories/supabase_auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_scaffold.dart';

/// Forgot-password screen (request a reset code).
///
/// Creates its own [AuthCubit] with the mock repository; to connect the server,
/// authentication is real via SupabaseAuthRepository.
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const SupabaseAuthRepository()),
      child: const _ForgotPasswordView(),
    );
  }
}

// The interactive part of the screen: the form and its local state.
class _ForgotPasswordView extends StatefulWidget {
  const _ForgotPasswordView();

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _errorMessage;
  // Becomes true after a successful send, so the screen switches to the confirmation card.
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // Submitting the form: first validate the email format; if valid, we clear
  // the previous error and ask the Cubit to send a reset code.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _errorMessage = null);
    context.read<AuthCubit>().sendPasswordReset(
          email: _emailController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    // The shared scaffold with the same Figma layout: the black card with its title and description,
    // and the form card topped by the lime "?" circle.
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
      // BlocConsumer combines two roles: listener for side effects (navigation
      // and snackbars) and builder for building the form according to the loading state,
      // and listenWhen ensures we only react to the result of this screen's operation.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.forgotPassword &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // On success we do not navigate immediately; we switch the screen to a confirmation card
          // telling the user the code is on its way to their email. On failure,
          // the error appears in a banner above the form.
          if (state.status == AuthStatus.success) {
            setState(() => _sent = true);
          } else if (state.status == AuthStatus.failure) {
            setState(() => _errorMessage = state.message);
          }
        },
        builder: (context, state) {
          // After a successful send we show the confirmation card instead of the form.
          if (_sent) {
            return _SentCard(email: _emailController.text.trim());
          }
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
                // The email field alone, with the shared format-validation rule.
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
                // The black pill request-link button; a loading indicator during the request.
                AuthPrimaryButton(
                  label: 'ابعت رابط إعادة التعيين',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 22),
                // The light-gray notice card with the lavender checkmark,
                // as in Figma: we do not reveal whether the email is registered or not.
                const _InfoCard(
                  text: 'لو البريد مسجل عندنا، الرابط في الطريق إليك.',
                ),
                const SizedBox(height: 20),
                // Bottom link for someone who remembered their password: back to sign in.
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

/// Light-gray notice card with rounded corners: a checkmark inside a lavender circle
/// with the notice text beside it, as in the Figma frame.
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
/// Post-send content inside the same form card; confirms that
/// the code was sent (in the mock version it is always 123456) and leads the user
/// to the set-a-new-password screen.
class _SentCard extends StatelessWidget {
  final String email;

  const _SentCard({required this.email});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoCard(
          text: 'لو البريد $email مسجّل عندنا، هتلاقي كود من 6 أرقام في '
              'الإنبوكس. في النسخة التجريبية الكود هو 123456.',
        ),
        const SizedBox(height: 24),
        // Navigate to the reset screen with push (stacked on top of the current one)
        // so the user can return to this card if needed.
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
