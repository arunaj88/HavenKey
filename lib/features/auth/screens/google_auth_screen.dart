import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_button.dart';
import '../providers/google_auth_provider.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_icon_badge.dart';
import '../widgets/tagline_footer.dart';

/// Progress and outcome of "Continue with Google" (Stitch "Google Auth States
/// (Mobile)", without its state preview buttons).
///
/// Needs a [GoogleAuthProvider] above it; the router supplies one.
class GoogleAuthScreen extends StatelessWidget {
  const GoogleAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<GoogleAuthProvider>();
    void openLogin() => context.go(AppRoutes.login);

    return PopScope(
      // Going back while connecting cancels; going back again leaves.
      canPop: !auth.isLoading,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) auth.cancel();
      },
      child: AuthFormLayout(
        form: switch (auth.status) {
          GoogleAuthStatus.loading => const _StateView(
            badge: _SpinnerBadge(),
            title: 'Connecting to Google...',
            message:
                'Complete sign-in in the official Google authentication '
                'window. You will return to HavenKey automatically.',
          ),
          GoogleAuthStatus.cancelled => _StateView(
            badge: const AuthIconBadge.large(
              Icons.cancel_outlined,
              background: AppColors.warningContainer,
              foreground: AppColors.onWarningContainer,
            ),
            title: 'Sign-In Cancelled',
            message:
                'You closed the Google sign-in window before completing '
                'authentication.',
            alert: const AppAlert.warning(
              'No changes were made to your HavenKey account.',
              icon: Icons.info_outline,
              gap: _alertGap,
            ),
            primary: ('Retry Google Sign-In', auth.retry),
            secondary: ('Sign in with Email', openLogin),
          ),
          GoogleAuthStatus.failed => _StateView(
            badge: const AuthIconBadge.large(
              Icons.error_outline,
              background: AppColors.errorContainer,
              foreground: AppColors.onErrorContainer,
            ),
            title: 'Authentication Failed',
            message:
                'We were unable to complete sign-in with Google at this '
                'moment.',
            alert: const AppAlert.error(
              'Please try again or choose an alternative login method.',
              gap: _alertGap,
            ),
            primary: ('Try Again', auth.retry),
            secondary: ('Use Email & Password', openLogin),
          ),
          GoogleAuthStatus.success => _StateView(
            badge: const AuthIconBadge.large(
              Icons.check_circle_outline,
              background: AppColors.successContainer,
              foreground: AppColors.onSuccessContainer,
            ),
            title: 'Google Sign-In Successful',
            message: 'Your Google account has been verified with HavenKey.',
            alert: AppAlert.success(
              'Signed in as ${auth.email}.',
              icon: Icons.verified_user_outlined,
              gap: _alertGap,
            ),
            // Open the dashboard instead, once there is one.
            primary: ('Continue to Dashboard', openLogin),
          ),
          GoogleAuthStatus.newUser => _StateView(
            badge: const AuthIconBadge.large(Icons.person_add_outlined),
            title: 'Welcome to HavenKey',
            message:
                'Your Google account is connected. Complete a quick basic '
                'profile setup to start managing your Kerala properties.',
            alert: AppAlert.info(
              'Connected as ${auth.email} (New Account).',
              gap: _alertGap,
            ),
            // Open Basic Profile Setup instead, once there is one.
            primary: ('Continue to Basic Profile Setup', openLogin),
          ),
        },
        footer: const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.sm),
          child: TaglineFooter(),
        ),
      ),
    );
  }
}

const double _alertGap = 10;

typedef _Action = (String label, VoidCallback onPressed);

/// The layout that every state shares.
class _StateView extends StatelessWidget {
  const _StateView({
    required this.badge,
    required this.title,
    required this.message,
    this.alert,
    this.primary,
    this.secondary,
  });

  final Widget badge;
  final String title;
  final String message;
  final AppAlert? alert;
  final _Action? primary;
  final _Action? secondary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final alert = this.alert;
    final primary = this.primary;
    final secondary = this.secondary;

    // Gaps next to buttons are smaller than the design's, because the touch
    // areas are taller than what is drawn.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: badge),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        if (alert != null) ...[const SizedBox(height: AppSpacing.lg), alert],
        if (primary != null) ...[
          const SizedBox(height: 22),
          AppButton(label: primary.$1, isExpanded: true, onPressed: primary.$2),
        ],
        if (secondary != null) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: secondary.$1,
            variant: AppButtonVariant.secondary,
            isExpanded: true,
            onPressed: secondary.$2,
          ),
        ],
      ],
    );
  }
}

/// A ring with a turning quarter, on a tile the size of the state icons.
class _SpinnerBadge extends StatefulWidget {
  const _SpinnerBadge();

  @override
  State<_SpinnerBadge> createState() => _SpinnerBadgeState();
}

class _SpinnerBadgeState extends State<_SpinnerBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotation = AnimationController(
    vsync: this,
    duration: AppMotion.spinnerRotation,
  )..repeat();

  @override
  void dispose() {
    _rotation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: AppColors.border),
      ),
      // The title says the same to screen readers.
      child: ExcludeSemantics(
        child: RotationTransition(
          turns: _rotation,
          child: const SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(
              value: 0.25,
              strokeWidth: 2,
              strokeAlign: CircularProgressIndicator.strokeAlignInside,
              color: AppColors.primary,
              backgroundColor: AppColors.primaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
