// Join-a-team page from the real invite link /join?code=...
// If the user is signed in they join immediately; if not, we save the code and send them
// to create an account or sign in, after which the router returns them here automatically
// to complete joining without losing the code.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/l10n/app_locale.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/supabase/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/supabase_team_repository.dart';

/// Invite code saved during sign-in or account creation.
abstract final class PendingInvite {
  /// Code pending completion of joining with it, or null.
  static String? code;
}

/// Team invite-link opening page.
class JoinTeamPage extends StatefulWidget {
  const JoinTeamPage({super.key, required this.code});

  /// Team code from the invite link.
  final String code;

  @override
  State<JoinTeamPage> createState() => _JoinTeamPageState();
}

class _JoinTeamPageState extends State<JoinTeamPage> {
  String _status = 'loading';
  String _message = '';

  @override
  void initState() {
    super.initState();
    _join();
  }

  /// Attempting to join, or directing the user to authentication while saving the code.
  Future<void> _join() async {
    if (widget.code.trim().isEmpty) {
      setState(() {
        _status = 'error';
        _message = 'رابط الدعوة ناقص كود الفريق.';
      });
      return;
    }
    if (!SupabaseConfig.isSignedIn) {
      PendingInvite.code = widget.code.trim();
      setState(() => _status = 'auth');
      return;
    }
    try {
      await const SupabaseTeamRepository().joinTeamByCode(widget.code);
      PendingInvite.code = null;
      if (!mounted) return;
      setState(() {
        _status = 'done';
        _message = 'انضممت للفريق بنجاح. أهلًا بيك في Slovac!';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = 'error';
        _message = 'ماقدرناش نضمك بالكود ده. اتأكد إن الرابط كامل وحاول تاني.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(36),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.t('دعوة فريق Slovac', 'Slovac Team Invite'),
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              if (_status == 'loading') ...[
                const Center(
                  child: CircularProgressIndicator(color: AppColors.lime),
                ),
                const SizedBox(height: 14),
                Text(
                  context.t('بنضمك للفريق...', 'Joining the team...'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.ibmPlexSansArabic(color: Colors.white70),
                ),
              ] else if (_status == 'auth') ...[
                Text(
                  context.t(
                    'اعمل حساب أو سجل دخول، وبعدها هنضمك للفريق تلقائيًا من غير ما تكتب الكود.',
                    'Create an account or sign in, then we will join you automatically.',
                  ),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white70,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () => context.go(AppRoutes.createAccount),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.onLime,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(context.t('اعمل حساب', 'Create account')),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.go(AppRoutes.signIn),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    context.t('عندي حساب — سجل دخول', 'I have an account'),
                  ),
                ),
              ] else ...[
                Icon(
                  _status == 'done'
                      ? Icons.check_circle_rounded
                      : Icons.error_outline_rounded,
                  color: AppColors.lime,
                  size: 54,
                ),
                const SizedBox(height: 14),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.white,
                    fontSize: 17,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: () => context.go(
                    _status == 'done' ? AppRoutes.team : AppRoutes.dashboard,
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.onLime,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(context.t('شوف الفريق', 'View team')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
