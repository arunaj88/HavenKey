import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_link.dart';
import '../providers/email_verification_provider.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_icon_badge.dart';
import '../widgets/tagline_footer.dart';

/// Asks a new user to open the link in their verification email (Stitch
/// "Email Verification (Mobile)", without its state preview buttons).
///
/// Needs an [EmailVerificationProvider] above it; the router supplies one.
class EmailVerificationScreen extends StatelessWidget {
  const EmailVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthFormLayout(
      form: Padding(
        // Balances the touch area below the last link, which would otherwise
        // push the content above the centre.
        padding: EdgeInsets.only(top: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _StatusBadge()),
            SizedBox(height: AppSpacing.md),
            _Heading(),
            SizedBox(height: AppSpacing.md),
            _EmailAddress(),
            _StatusAlert(),
            // The rest of the design's 16 px is the button's touch area.
            SizedBox(height: 14),
            _Actions(),
          ],
        ),
      ),
      footer: Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: TaglineFooter(),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge();

  @override
  Widget build(BuildContext context) {
    final status = context.select<EmailVerificationProvider, _Status>(
      (verification) => verification.status,
    );
    return switch (status) {
      _Status.pending => const AuthIconBadge.large(
        Icons.mark_email_unread_outlined,
      ),
      _Status.resent => const AuthIconBadge.large(
        Icons.mark_email_read_outlined,
      ),
      _Status.verified => const AuthIconBadge.large(
        Icons.verified_user_outlined,
        background: AppColors.successContainer,
        foreground: AppColors.onSuccessContainer,
      ),
      _Status.expired => const AuthIconBadge.large(
        Icons.schedule,
        background: AppColors.warningContainer,
        foreground: AppColors.onWarningContainer,
      ),
      _Status.failed => const AuthIconBadge.large(
        Icons.error_outline,
        background: AppColors.errorContainer,
        foreground: AppColors.onErrorContainer,
      ),
    };
  }
}

typedef _Status = EmailVerificationStatus;

class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      spacing: AppSpacing.xs,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Verify Your Email',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            "We've sent a verification link to your registered email address. "
            'Please verify your email to secure your HavenKey account.',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmailAddress extends StatelessWidget {
  const _EmailAddress();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadius.controlAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          const Icon(
            Icons.mail_outline,
            size: AppSizes.iconSm,
            color: AppColors.primary,
          ),
          Flexible(
            child: Text(
              context.read<EmailVerificationProvider>().maskedEmail,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusAlert extends StatelessWidget {
  const _StatusAlert();

  @override
  Widget build(BuildContext context) {
    final status = context.select<EmailVerificationProvider, _Status>(
      (verification) => verification.status,
    );
    final maskedEmail = context.read<EmailVerificationProvider>().maskedEmail;
    final alert = switch (status) {
      _Status.pending => null,
      _Status.resent => AppAlert.success(
        'A fresh verification link was sent to $maskedEmail.',
        title: 'Verification email resent',
      ),
      _Status.verified => const AppAlert.success(
        'Your HavenKey account is now secured and ready.',
        title: 'Email successfully verified',
      ),
      _Status.expired => const AppAlert.warning(
        'Your previous link has expired. Request a new verification email '
        'below.',
        title: 'Verification link expired',
      ),
      _Status.failed => const AppAlert.error(
        'We could not confirm your email yet. Please retry or resend the link.',
        title: 'Verification failed',
      ),
    };
    if (alert == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: alert,
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final verification = context.watch<EmailVerificationProvider>();
    final secondsLeft = verification.secondsLeft;

    // Gaps are smaller than the design's 12 px, because the touch areas are
    // taller than what is drawn.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: switch (verification.status) {
            _Status.verified => 'Continue to HavenKey',
            _Status.failed => 'Retry Verification',
            _ => "I've Verified My Email",
          },
          isLoading: verification.isVerifying,
          isExpanded: true,
          onPressed: verification.isVerified
              // Open the dashboard instead, once there is one.
              ? () => context.go(AppRoutes.login)
              : verification.verify,
        ),
        if (!verification.isVerified) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: secondsLeft > 0
                ? 'Resend Verification Email (${secondsLeft}s)'
                : 'Resend Verification Email',
            variant: AppButtonVariant.secondary,
            disabledColor: AppColors.onSurfaceVariant,
            isExpanded: true,
            onPressed: verification.canResend ? verification.resend : null,
          ),
          if (secondsLeft > 0) ...[
            const SizedBox(height: 10),
            Text(
              'You can request another link in ${secondsLeft}s.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                // Stops the text shifting as the seconds change.
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
        const SizedBox(height: 2),
        Center(
          child: AppLink(
            label: 'Change Email Address',
            onPressed: () => context.go(AppRoutes.registration),
          ),
        ),
      ],
    );
  }
}
