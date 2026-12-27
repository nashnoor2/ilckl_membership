import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/auth_error_store.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';
import '../../shell/presentation/member_shell.dart';
import 'login_screen.dart';
import 'reset_password_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _checkedUserId;
  Future<bool>? _accessFuture;
  bool _inPasswordRecovery = false;

  Future<bool> _verifyMemberAccess(String userId) async {
    final supabase = Supabase.instance.client;

    try {
      final member = await supabase
          .from('members')
          .select('membership_status, expiry_date')
          .eq('user_id', userId)
          .maybeSingle();

      if (member == null) {
        AuthErrorStore.message =
            'Unable to verify membership. No member record was found for this account.';
        await supabase.auth.signOut();
        return false;
      }

      final status = (member['membership_status'] ?? '').toString();

      if (status == 'Pending') {
        AuthErrorStore.message =
            'Your membership application is still pending approval.';
        await supabase.auth.signOut();
        return false;
      }

      if (status == 'Rejected') {
        AuthErrorStore.message =
            'Your membership application has been rejected.';
        await supabase.auth.signOut();
        return false;
      }

      if (status == 'Deactivated') {
        AuthErrorStore.message = 'Your account has been deactivated.';
        await supabase.auth.signOut();
        return false;
      }

      if (status == 'Expired') {
        AuthErrorStore.message = 'Your membership has expired.';
        await supabase.auth.signOut();
        return false;
      }

      final expiryDate = member['expiry_date'];
      if (expiryDate != null) {
        final expiry = DateTime.tryParse(expiryDate.toString());
        if (expiry != null && expiry.isBefore(DateTime.now())) {
          AuthErrorStore.message =
              'Your membership has expired. Please renew your membership.';
          await supabase.auth.signOut();
          return false;
        }
      }

      return true;
    } catch (e) {
      AuthErrorStore.message = 'Unable to verify membership. ($e)';
      await supabase.auth.signOut();
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;

    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final event = snapshot.data?.event;
        if (event == AuthChangeEvent.passwordRecovery) {
          _inPasswordRecovery = true;
        } else if (event == AuthChangeEvent.signedOut) {
          _inPasswordRecovery = false;
          _checkedUserId = null;
          _accessFuture = null;
        }

        if (_inPasswordRecovery) {
          return ResetPasswordScreen(
            onComplete: () {
              if (mounted) {
                setState(() {
                  _inPasswordRecovery = false;
                });
              }
            },
          );
        }

        final session = auth.currentSession;
        if (session == null) {
          _checkedUserId = null;
          _accessFuture = null;
          return const LoginScreen();
        }

        final userId = session.user.id;
        if (_checkedUserId != userId || _accessFuture == null) {
          _checkedUserId = userId;
          _accessFuture = _verifyMemberAccess(userId);
        }

        return FutureBuilder<bool>(
          future: _accessFuture,
          builder: (context, accessSnapshot) {
            if (accessSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: AppColors.canvas,
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IlcklMark(size: 64),
                      SizedBox(height: 20),
                      CircularProgressIndicator(color: AppColors.teal),
                      SizedBox(height: 14),
                      Text(
                        'Verifying your membership…',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (accessSnapshot.data == true) {
              return const MemberShell();
            }

            return const LoginScreen();
          },
        );
      },
    );
  }
}
