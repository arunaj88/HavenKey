import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_button.dart';
import '../providers/check_email_provider.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_icon_badge.dart';
import '../widgets/tagline_footer.dart';

/// Confirms that a reset link was sent (Stitch "Reset Email Confirmation
/// (Mobile)").
///
/// Needs a [CheckEmailProvider] above it; the router supplies one.
class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({required this.email, super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    final hasResent = context.select<CheckEmailProvider, bool>(
      (resend) => resend.hasResent,
    );
    return AuthFormLayout(
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: AuthIconBadge.large(Icons.mark_email_read_outlined),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Heading(),
          const SizedBox(height: AppSpacing.lg),
          _EmailAddress(email),
          if (hasResent) ...[
            const SizedBox(height: AppSpacing.lg),
            const AppAlert.success(
              'A new password reset link has been sent to your email.',
              isCompact: true,
            ),
          ],
          // The rest of the design's 24 px is the button's touch area.
          const SizedBox(height: 22),
          const _Actions(),
        ],
      ),
      footer: const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.sm),
        child: TaglineFooter(),
      ),
    );
  }
}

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
            'Check Your Email',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium,
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            "We've sent a password reset link to your registered email "
            'address.',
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
  const _EmailAddress(this.email);

  final String email;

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
            child: Text(email, style: Theme.of(context).textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final resend = context.watch<CheckEmailProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: 'Back to Login',
          isExpanded: true,
          onPressed: () => context.go(AppRoutes.login),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: 'Resend Email',
          variant: AppButtonVariant.secondary,
          disabledColor: AppColors.onSurfaceVariant,
          isExpanded: true,
          onPressed: resend.canResend ? resend.resend : null,
        ),
        const SizedBox(height: 14),
        Text(
          resend.canResend
              ? "Didn't receive the link? You can request a new email now."
              : 'You can resend the email in ${resend.secondsLeft}s. '
                    "Didn't receive it? Check your spam folder.",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            // Stops the text shifting as the seconds change.
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
