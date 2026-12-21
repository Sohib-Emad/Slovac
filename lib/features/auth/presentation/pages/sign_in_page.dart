// ==========================================================================
// File: sign-in screen
// --------------------------------------------------------------------------
// Purpose: an existing user signs in with email and password, matching the Figma frame
// (a black card on the left and a white form card on the right). On success they move to
// the dashboard, and on failure the error appears above the form. The current implementation
// is a mock: it fails only if the password is wrong.
// ==========================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:slovac/core/router/app_routes.dart';

import '../../data/repositories/supabase_auth_repository.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_scaffold.dart';

/// Sign-in screen.
///
/// Creates its own [AuthCubit] with the mock repository; to connect the server,
/// authentication is real via SupabaseAuthRepository.
class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(const SupabaseAuthRepository()),
      child: const _SignInView(),
    );
  }
}

// The interactive part of the screen: the form and its local state (error message).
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

  // Submitting the form: first validate the email format and that the password is 6+
  // characters; if any check fails, the message appears under the field and nothing is
  // sent. Then we clear the previous error and ask the Cubit to sign in.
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
    // The shared scaffold with the same Figma layout: the black card with this screen's own
    // title and description, and the form card titled "Sign in".
    return AuthScaffold(
      heroTitle: 'رجوعك للتدريب\nيبدأ من هنا.',
      heroSubtitle: 'خطتك وسباقاتك وتقرير أدائك مستنيينك زي ما سيبتهم.',
      title: 'تسجيل الدخول',
      subtitle: 'أهلًا بيك تاني في Slovac',
      // BlocConsumer combines two roles: listener for side effects (navigation
      // and snackbars) and builder for building the form according to the loading state,
      // and listenWhen ensures we only react to the result of this screen's operation.
      child: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (previous, current) =>
            current.action == AuthAction.signIn &&
            current.status != AuthStatus.loading,
        listener: (context, state) {
          // On success: move to the dashboard with go so the user cannot return
          // to the sign-in screen with the back button. On failure:
          // show the error in a banner above the form and a snackbar together.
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
                // The email and password fields and their validation rules,
                // written left to right because they are Latin-script.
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
                // The bold "Forgot password?" link aligned right below
                // the fields as in Figma, disabled while loading so the user does not
                // leave in the middle of the request.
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
                // The black pill sign-in button; shows a loading indicator during the request.
                AuthPrimaryButton(
                  label: 'دخول',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
                const SizedBox(height: 26),
                const AuthDivider(),
                const SizedBox(height: 20),
                // Bottom link for someone with no account yet: goes to create account.
                AuthFooterLink(
                  question: 'لسه معندكش حساب؟',
                  linkLabel: 'أنشئ حساب',
                  onTap: () => context.go(AppRoutes.createAccount),
                ),
                const SizedBox(height: 26),
                // The lime ICPC Training badge at the bottom left as in Figma.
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
