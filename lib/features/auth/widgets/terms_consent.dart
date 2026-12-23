import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_checkbox.dart';

/// Consent checkbox with links to both documents. Tapping the text around the
/// links also toggles it.
class TermsConsent extends StatefulWidget {
  const TermsConsent({
    required this.value,
    required this.onChanged,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
    this.focusNode,
    this.errorText,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;
  final FocusNode? focusNode;
  final String? errorText;

  @override
  State<TermsConsent> createState() => _TermsConsentState();
}

class _TermsConsentState extends State<TermsConsent> {
  late final _termsTap = TapGestureRecognizer()
    ..onTap = () => widget.onOpenTerms();
  late final _privacyTap = TapGestureRecognizer()
    ..onTap = () => widget.onOpenPrivacy();

  /// Medium weight at the size of the surrounding text.
  static final TextStyle _linkStyle = AppTypography.labelLg.copyWith(
    fontSize: AppTypography.bodySm.fontSize,
    height: AppTypography.bodySm.height,
    color: AppColors.primary,
  );

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bodySmall = Theme.of(context).textTheme.bodySmall;
    final errorText = widget.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Screen readers use the checkbox itself.
          excludeFromSemantics: true,
          onTap: () => widget.onChanged(!widget.value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            child: Row(
              spacing: 10,
              children: [
                AppCheckboxControl(
                  value: widget.value,
                  onChanged: widget.onChanged,
                  focusNode: widget.focusNode,
                  hasError: errorText != null,
                  semanticLabel:
                      'I agree to the Terms of Service and Privacy Policy',
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'I agree to the ',
                      children: [
                        TextSpan(
                          text: 'Terms of Service',
                          style: _linkStyle,
                          recognizer: _termsTap,
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: _linkStyle,
                          recognizer: _privacyTap,
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    style: bodySmall?.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            // Keeps the message clear of the button below.
            padding: const EdgeInsets.only(bottom: 14),
            child: Semantics(
              liveRegion: true,
              child: Text(
                errorText,
                style: bodySmall?.copyWith(color: AppColors.error),
              ),
            ),
          ),
      ],
    );
  }
}
