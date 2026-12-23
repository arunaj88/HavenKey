import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_alert.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/forgot_password_provider.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/auth_icon_badge.dart';
import '../widgets/tagline_footer.dart';

/// Password reset request (Stitch "Forgot Password (Mobile)").
///
/// Needs a [ForgotPasswordProvider] above it; the router supplies one.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthFormLayout(
      form: Padding(
        // Balances the touch area below the last link, which would otherwise
        // push the content above the centre.
        padding: EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [_Heading(), _ForgotPasswordForm()],
        ),
      ),
      footer: Padding(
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AuthIconBadge(Icons.lock_reset),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          header: true,
          child: Text('Forgot Your Password?', style: textTheme.headlineMedium),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          "No worries. Enter your registered email address and we'll send you "
          'a link to reset your password.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ForgotPasswordForm extends StatefulWidget {
  const _ForgotPasswordForm();

  @override
  State<_ForgotPasswordForm> createState() => _ForgotPasswordFormState();
}

class _ForgotPasswordFormState extends State<_ForgotPasswordForm> {
  final _emailFocus = FocusNode();

  @override
  void dispose() {
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _sendResetLink() async {
    final form = context.read<ForgotPasswordProvider>();
    if (form.isSubmitting) return;
    FocusScope.of(context).unfocus();

    final sentTo = await form.sendResetLink();
    if (!mounted) return;
    if (sentTo != null) {
      context.go(AppRoutes.checkEmail, extra: sentTo);
    } else if (form.hasEmailError) {
      _emailFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = context.watch<ForgotPasswordProvider>();
    final sentTo = form.sentTo;

    // Gaps next to the button and link are smaller than the design's, because
    // their touch areas are taller than what is drawn.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (form.hasEmailError) ...[
          const AppAlert.error(
            'Please enter a valid email address to receive your reset link.',
          ),
          const SizedBox(height: AppSpacing.lg),
        ] else if (sentTo != null) ...[
          // Seen when coming back from Check Your Email.
          AppAlert.success(
            'Reset link sent to $sentTo. Please check your inbox.',
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        AppTextField(
          // Keeps the text and focus when an alert appears above.
          key: const ValueKey('email'),
          label: 'Email address',
          hint: 'name@domain.com',
          prefixIcon: Icons.mail_outline,
          focusNode: _emailFocus,
          errorText: form.hasEmailError
              ? 'Enter a valid registered email address.'
              : null,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          onChanged: form.setEmail,
          onSubmitted: (_) => _sendResetLink(),
        ),
        const SizedBox(height: 14),
        AppButton(
          label: 'Send Reset Link',
          loadingLabel: 'Sending...',
          isLoading: form.isSubmitting,
          isExpanded: true,
          onPressed: _sendResetLink,
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: AppLink(
            label: 'Back to Login',
            icon: Icons.arrow_back,
            onPressed: () => context.go(AppRoutes.login),
          ),
        ),
      ],
    );
  }
}
