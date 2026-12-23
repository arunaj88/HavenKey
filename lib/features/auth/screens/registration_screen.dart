import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_select_field.dart';
import '../../../core/widgets/app_text_field.dart';
import '../providers/registration_provider.dart';
import '../widgets/auth_account_prompt.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/country_picker.dart';
import '../widgets/google_logo.dart';
import '../widgets/or_divider.dart';
import '../widgets/terms_consent.dart';

/// Sign-up form (Stitch "Registration Screen (Mobile)").
///
/// Needs a [RegistrationProvider] above it; the router supplies one.
class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      isFormCentered: false,
      form: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [_Heading(), _RegistrationForm()],
      ),
      footer: AuthAccountPrompt(
        question: 'Already have an account?',
        linkLabel: 'Sign In',
        onPressed: () => context.go(AppRoutes.login),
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
          child: Text('Create Your Account', style: textTheme.headlineMedium),
        ),
        Text(
          'Start managing your properties remotely.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _RegistrationForm extends StatefulWidget {
  const _RegistrationForm();

  @override
  State<_RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<_RegistrationForm> {
  final _fullNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();
  final _countryFocus = FocusNode();
  final _termsFocus = FocusNode();

  @override
  void dispose() {
    _fullNameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    _countryFocus.dispose();
    _termsFocus.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    final registration = context.read<RegistrationProvider>();
    if (registration.isSubmitting) return;
    FocusScope.of(context).unfocus();

    // The address submitted, even if the field is edited while waiting.
    final email = registration.email;
    final isCreated = await registration.createAccount();
    if (!mounted) return;
    if (isCreated) {
      context.go(AppRoutes.emailVerification, extra: email);
    } else {
      _focusFirstError(registration);
    }
  }

  void _focusFirstError(RegistrationProvider registration) {
    final firstInvalid = [
      (registration.fullNameError, _fullNameFocus),
      (registration.emailError, _emailFocus),
      (registration.passwordError, _passwordFocus),
      (registration.confirmPasswordError, _confirmPasswordFocus),
      (registration.countryError, _countryFocus),
      (registration.termsError, _termsFocus),
    ].where((field) => field.$1 != null).firstOrNull?.$2;
    if (firstInvalid == null) return;

    firstInvalid.requestFocus();
    // Text fields scroll themselves into view, the other two do not.
    final target = firstInvalid.context;
    if (target != null &&
        (firstInvalid == _countryFocus || firstInvalid == _termsFocus)) {
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: AppMotion.surfaceEnter,
        curve: AppMotion.standard,
      );
    }
  }

  Future<void> _selectCountry() async {
    final registration = context.read<RegistrationProvider>();
    // Otherwise the keyboard would return when the list closes.
    FocusScope.of(context).unfocus();
    final country = await showCountryPicker(
      context,
      selected: registration.country,
    );
    if (country != null && mounted) registration.setCountry(country);
  }

  void _continueWithGoogle() {
    // Unfocusing the field itself keeps the keyboard closed on return.
    FocusManager.instance.primaryFocus?.unfocus();
    context.go(
      AppRoutes.registrationGoogle,
      extra: context.read<RegistrationProvider>().email,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final registration = context.watch<RegistrationProvider>();

    // The design's gaps are 16 px. Those next to buttons and the checkbox are
    // smaller here, because their touch areas are taller than what is drawn.
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Full Name',
            hint: 'e.g., Arjun Menon',
            focusNode: _fullNameFocus,
            errorText: registration.fullNameError,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            onChanged: registration.setFullName,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Email Address',
            hint: 'name@domain.com',
            prefixIcon: Icons.mail_outline,
            focusNode: _emailFocus,
            errorText: registration.emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            onChanged: registration.setEmail,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Password',
            hint: 'Create a password',
            helperText: Validators.newPasswordRule,
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            focusNode: _passwordFocus,
            errorText: registration.passwordError,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: registration.setPassword,
            // The default next stop would be the show/hide button.
            onSubmitted: (_) => _confirmPasswordFocus.requestFocus(),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            focusNode: _confirmPasswordFocus,
            errorText: registration.confirmPasswordError,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            onChanged: registration.setConfirmPassword,
          ),
          const SizedBox(height: AppSpacing.md),
          AppSelectField(
            label: 'Country of Residence',
            placeholder: 'Select your country',
            value: registration.country?.name,
            focusNode: _countryFocus,
            errorText: registration.countryError,
            onPressed: _selectCountry,
          ),
          const SizedBox(height: 5),
          TermsConsent(
            value: registration.hasAcceptedTerms,
            focusNode: _termsFocus,
            errorText: registration.termsError,
            onChanged: registration.setHasAcceptedTerms,
            onOpenTerms: () =>
                _showMessage('The Terms of Service are not available yet.'),
            onOpenPrivacy: () =>
                _showMessage('The Privacy Policy is not available yet.'),
          ),
          AppButton(
            label: 'Create Account',
            loadingLabel: 'Creating account...',
            isLoading: registration.isSubmitting,
            isExpanded: true,
            onPressed: _createAccount,
          ),
          const SizedBox(height: 10),
          const OrDivider(),
          const SizedBox(height: 10),
          AppButton(
            label: 'Continue with Google',
            variant: AppButtonVariant.secondary,
            leading: const GoogleLogo(),
            isExpanded: true,
            onPressed: registration.isSubmitting ? null : _continueWithGoogle,
          ),
        ],
      ),
    );
  }
}
