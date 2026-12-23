import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import 'app_card.dart';

/// Shows one headline figure, such as rent collected this year.
class AppMetricCard extends StatelessWidget {
  const AppMetricCard({
    required this.label,
    required this.value,
    this.icon,
    this.footer,
    super.key,
  });

  final String label;

  /// Already formatted for display, for example "₹14,20,000".
  final String value;
  final IconData? icon;

  /// Supporting line under the figure, such as a trend.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final icon = this.icon;
    final footer = this.footer;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (icon != null)
                Icon(icon, size: AppSizes.iconMd, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            footer,
          ],
        ],
      ),
    );
  }
}
