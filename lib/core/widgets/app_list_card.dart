import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import 'app_card.dart';

/// A tappable row card with an optional leading tile, a title and a subtitle.
class AppListCard extends StatelessWidget {
  const AppListCard({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.trailingIcon = Icons.chevron_right,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Shown in a 44 px rounded tile: an [Icon], initials or a thumbnail.
  final Widget? leading;
  final IconData trailingIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final leading = this.leading;
    final subtitle = this.subtitle;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          if (leading != null) ...[
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: AppRadius.controlAll,
              ),
              child: IconTheme.merge(
                data: const IconThemeData(color: AppColors.primary),
                child: DefaultTextStyle.merge(
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                  child: leading,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(trailingIcon, size: AppSizes.iconMd),
        ],
      ),
    );
  }
}
