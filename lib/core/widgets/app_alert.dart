import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// A tinted message box for the outcome of an action (Stitch "Alert").
class AppAlert extends StatelessWidget {
  const AppAlert.error(
    this.message, {
    this.title,
    this.icon = Icons.error_outline,
    this.gap,
    this.isCompact = false,
    super.key,
  }) : _color = AppColors.error,
       _background = AppColors.errorContainer,
       _foreground = AppColors.onErrorContainer;

  const AppAlert.warning(
    this.message, {
    this.title,
    this.icon = Icons.warning_amber,
    this.gap,
    this.isCompact = false,
    super.key,
  }) : _color = AppColors.warning,
       _background = AppColors.warningContainer,
       _foreground = AppColors.onWarningContainer;

  const AppAlert.success(
    this.message, {
    this.title,
    this.icon = Icons.check_circle_outline,
    this.gap,
    this.isCompact = false,
    super.key,
  }) : _color = AppColors.success,
       _background = AppColors.successContainer,
       _foreground = AppColors.onSuccessContainer;

  const AppAlert.info(
    this.message, {
    this.title,
    this.icon = Icons.info_outline,
    this.gap,
    this.isCompact = false,
    super.key,
  }) : _color = AppColors.secondary,
       _background = AppColors.secondaryContainer,
       _foreground = AppColors.onSecondaryContainer;

  final String message;

  /// Shown above [message].
  final String? title;
  final IconData icon;

  /// Between the icon and the text. Defaults to the size for this layout.
  final double? gap;

  /// Slightly smaller, with the icon in the status colour.
  final bool isCompact;
  final Color _color;
  final Color _background;
  final Color _foreground;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = this.title;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: EdgeInsets.all(isCompact ? 12 : 14),
        decoration: BoxDecoration(
          color: _background,
          borderRadius: AppRadius.controlAll,
          border: Border.all(color: _color.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap ?? (isCompact || title != null ? 10 : 12),
          children: [
            Icon(
              icon,
              size: isCompact ? AppSizes.iconSm : AppSizes.iconMd,
              color: isCompact ? _color : _foreground,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  if (title != null)
                    Text(
                      title,
                      style: textTheme.labelLarge?.copyWith(color: _foreground),
                    ),
                  Text(
                    message,
                    style: textTheme.bodySmall?.copyWith(color: _foreground),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
