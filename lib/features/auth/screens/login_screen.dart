import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_checkbox.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/login_provider.dart';
import '../widgets/auth_account_prompt.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/google_logo.dart';
import '../widgets/or_divider.dart';

/// Sign-in form (Stitch "Login Screen (Mobile)").
///
/// Needs a [LoginProvider] above it; the router supplies one.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      form: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [_Heading(), _LoginForm()],
      ),
      footer: AuthAccountPrompt(
        question: "Don't have an account?",
        linkLabel: 'Create Account',
        onPressed: () => context.go(AppRoutes.registration),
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
      spacing: AppSpacing.xxs,
      children: [
        Semantics(
          header: true,
          child: Text('Welcome Back', style: textTheme.headlineMedium),
        ),
        Text(
          'Sign in to manage your properties.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final login = context.read<LoginProvider>();
    if (login.isSubmitting) return;
    FocusScope.of(context).unfocus();

    final isSignedIn = await login.signIn();
    if (!mounted) return;
    if (isSignedIn) {
      _showMessage('Demo sign-in successful. No real account was used.');
    } else if (login.emailError != null) {
      _emailFocus.requestFocus();
    } else if (login.passwordError != null) {
      _passwordFocus.requestFocus();
    }
  }

  void _continueWithGoogle() {
    // Unfocusing the field itself keeps the keyboard closed on return.
    FocusManager.instance.primaryFocus?.unfocus();
    context.go(
      AppRoutes.loginGoogle,
      extra: context.read<LoginProvider>().email,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final login = context.watch<LoginProvider>();

    // The design's gaps are 16 px. Those next to buttons, links and the
    // checkbox are smaller here, because their touch areas are taller than
    // what is drawn.
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Email address',
            hint: 'name@domain.com',
            prefixIcon: Icons.mail_outline,
            focusNode: _emailFocus,
            errorText: login.emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            onChanged: login.setEmail,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Password',
            hint: 'Enter your password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            focusNode: _passwordFocus,
            errorText: login.passwordError,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onChanged: login.setPassword,
            onSubmitted: (_) => _signIn(),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              AppCheckbox(
                label: 'Remember me',
                value: login.rememberMe,
                onChanged: login.setRememberMe,
              ),
              AppLink(
                label: 'Forgot Password?',
                onPressed: () => context.go(AppRoutes.forgotPassword),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: 'Sign In',
            loadingLabel: 'Signing in...',
            isLoading: login.isSubmitting,
            isExpanded: true,
            onPressed: _signIn,
          ),
          const SizedBox(height: 14),
          const OrDivider(),
          const SizedBox(height: 14),
          AppButton(
            label: 'Continue with Google',
            variant: AppButtonVariant.secondary,
            leading: const GoogleLogo(),
            isExpanded: true,
            onPressed: login.isSubmitting ? null : _continueWithGoogle,
          ),
        ],
      ),
    );
  }
}
