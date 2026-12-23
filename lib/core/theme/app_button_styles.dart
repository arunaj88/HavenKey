import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_typography.dart';

/// Button styles from the Stitch `button-*` components.
///
/// The theme applies these to Material's own buttons, so a plain
/// [FilledButton] matches the design as well.
abstract final class AppButtonStyles {
  static final ButtonStyle primary = _filled(
    color: AppColors.primary,
    activeColor: AppColors.primaryHover,
    foreground: AppColors.onPrimary,
    ringColor: AppColors.primary,
  );

  static final ButtonStyle destructive = _filled(
    color: AppColors.error,
    activeColor: Color.lerp(AppColors.error, Colors.black, 0.12)!,
    foreground: AppColors.onError,
    ringColor: AppColors.error,
  );

  static final ButtonStyle secondary = _base(AppColors.primary).copyWith(
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return AppColors.surface;
      if (states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.hovered)) {
        return AppColors.primaryContainer;
      }
      return AppColors.surface;
    }),
    foregroundColor: _foreground(AppColors.primary),
    iconColor: _foreground(AppColors.primary),
    side: WidgetStateProperty.resolveWith((states) {
      final isHovered =
          states.contains(WidgetState.hovered) &&
          !states.contains(WidgetState.disabled);
      return BorderSide(
        color: isHovered ? AppColors.secondary : AppColors.border,
      );
    }),
  );

  static final ButtonStyle tertiary = _base(AppColors.primary).copyWith(
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return Colors.transparent;
      if (states.contains(WidgetState.pressed) ||
          states.contains(WidgetState.hovered)) {
        return AppColors.primaryContainer;
      }
      return Colors.transparent;
    }),
    foregroundColor: _foreground(AppColors.secondary),
    iconColor: _foreground(AppColors.secondary),
  );

  /// Text only: no padding or background, but a full-size touch area.
  static final ButtonStyle link = _base(AppColors.primary).copyWith(
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    minimumSize: const WidgetStatePropertyAll(Size.zero),
    tapTargetSize: MaterialTapTargetSize.padded,
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.hovered)
          ? AppColors.primary
          : AppColors.secondary,
    ),
  );

  /// Square, outlined, icon-only button.
  static final ButtonStyle icon = secondary.copyWith(
    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
    fixedSize: const WidgetStatePropertyAll(Size.square(AppSizes.control)),
    minimumSize: const WidgetStatePropertyAll(Size.square(AppSizes.control)),
    iconSize: const WidgetStatePropertyAll(AppSizes.iconMd),
  );

  static ButtonStyle _filled({
    required Color color,
    required Color activeColor,
    required Color foreground,
    required Color ringColor,
  }) {
    return _base(ringColor).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.surfaceVariant;
        }
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)) {
          return activeColor;
        }
        return color;
      }),
      foregroundColor: _foreground(foreground),
      iconColor: _foreground(foreground),
    );
  }

  static WidgetStateProperty<Color> _foreground(Color color) {
    return WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? AppColors.textSecondary.withValues(alpha: 0.6)
          : color,
    );
  }

  static ButtonStyle _base(Color ringColor) {
    return ButtonStyle(
      textStyle: const WidgetStatePropertyAll(AppTypography.labelLg),
      minimumSize: const WidgetStatePropertyAll(Size(64, AppSizes.control)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
      ),
      iconSize: const WidgetStatePropertyAll(AppSizes.iconSm),
      elevation: const WidgetStatePropertyAll(0),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      visualDensity: VisualDensity.standard,
      animationDuration: AppMotion.stateChange,
      backgroundBuilder: (context, states, child) {
        final content = child ?? const SizedBox.shrink();
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.controlAll,
              // A stroke alignment of 3 leaves a 2 px gap before the ring.
              side: states.contains(WidgetState.focused)
                  ? BorderSide(
                      color: ringColor,
                      width: AppSizes.focusRing,
                      strokeAlign: 3,
                    )
                  : BorderSide.none,
            ),
          ),
          child: content,
        );
      },
    );
  }
}
