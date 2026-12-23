import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';

/// A decorative icon on a pale blue tile, above a heading.
class AuthIconBadge extends StatelessWidget {
  const AuthIconBadge(this.icon, {super.key})
    : _isLarge = false,
      background = AppColors.primaryContainer,
      foreground = AppColors.onPrimaryContainer;

  const AuthIconBadge.large(
    this.icon, {
    this.background = AppColors.primaryContainer,
    this.foreground = AppColors.onPrimaryContainer,
    super.key,
  }) : _isLarge = true;

  final IconData icon;
  final Color background;
  final Color foreground;
  final bool _isLarge;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _isLarge ? 64 : 44,
      height: _isLarge ? 64 : 44,
      decoration: BoxDecoration(
        color: background,
        borderRadius: _isLarge ? AppRadius.cardAll : AppRadius.controlAll,
      ),
      child: Icon(icon, size: _isLarge ? 32 : 22, color: foreground),
    );
  }
}
