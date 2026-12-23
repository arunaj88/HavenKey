import 'package:flutter/material.dart';

import '../theme/app_button_styles.dart';
import '../theme/app_dimensions.dart';

/// A text link with a full-size touch area.
class AppLink extends StatelessWidget {
  const AppLink({
    required this.label,
    required this.onPressed,
    this.color,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Defaults to the secondary blue.
  final Color? color;

  /// Shown before the label.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return TextButton(
      onPressed: onPressed,
      style: color == null
          ? AppButtonStyles.link
          : AppButtonStyles.link.copyWith(
              foregroundColor: WidgetStatePropertyAll(color),
            ),
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                Icon(icon, size: AppSizes.iconSm),
                Flexible(child: Text(label)),
              ],
            ),
    );
  }
}
