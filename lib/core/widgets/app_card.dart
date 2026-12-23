import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// A white, bordered surface. Becomes interactive when [onTap] is set.
///
/// Set [padding] to [EdgeInsets.zero] for edge-to-edge content such as a
/// property photo; the content is clipped to the card's corners.
class AppCard extends StatefulWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final onTap = widget.onTap;
    final isInteractive = onTap != null;
    final content = Padding(padding: widget.padding, child: widget.child);

    return AnimatedContainer(
      duration: AppMotion.stateChange,
      curve: AppMotion.standard,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardAll,
        boxShadow: AppShadows.sm,
      ),
      // Drawn on top so that edge-to-edge content cannot cover the border.
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.cardAll,
        border: isInteractive && _isFocused
            ? Border.all(color: AppColors.primary, width: AppSizes.focusRing)
            : Border.all(
                color: isInteractive && _isHovered
                    ? AppColors.secondary
                    : AppColors.border,
              ),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: AppRadius.cardAll,
        clipBehavior: Clip.antiAlias,
        child: isInteractive
            ? Semantics(
                button: true,
                child: InkWell(
                  onTap: onTap,
                  onHover: (value) => setState(() => _isHovered = value),
                  onFocusChange: (value) => setState(() => _isFocused = value),
                  splashFactory: NoSplash.splashFactory,
                  hoverColor: Colors.transparent,
                  focusColor: Colors.transparent,
                  highlightColor: AppColors.primaryContainer.withValues(
                    alpha: 0.4,
                  ),
                  child: content,
                ),
              )
            : content,
      ),
    );
  }
}
