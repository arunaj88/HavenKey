import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_link.dart';

/// Footer that offers the other account form, for example "Don't have an
/// account? Create Account".
class AuthAccountPrompt extends StatelessWidget {
  const AuthAccountPrompt({
    required this.question,
    required this.linkLabel,
    required this.onPressed,
    super.key,
  });

  final String question;
  final String linkLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        children: [
          Text(
            question,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          AppLink(
            label: linkLabel,
            color: AppColors.primary,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
