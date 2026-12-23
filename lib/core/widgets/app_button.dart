import 'package:flutter/material.dart';

import '../theme/app_button_styles.dart';
import '../theme/app_dimensions.dart';

enum AppButtonVariant { primary, secondary, tertiary, destructive }

/// The standard HavenKey button.
///
/// Pass a null [onPressed] to disable it. While [isLoading] is true it ignores
/// taps but keeps its colour, as in the Stitch loading state.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.leading,
    this.isLoading = false,
    this.loadingLabel,
    this.isExpanded = false,
    this.disabledColor,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Usually an [Icon]; can be any small widget, such as a provider logo.
  final Widget? leading;
  final bool isLoading;

  /// Replaces [label] while loading, for example "Saving...".
  final String? loadingLabel;

  /// Fills the available width.
  final bool isExpanded;

  /// Text colour while disabled, where the usual faded one is too faint.
  final Color? disabledColor;

  ButtonStyle _style(ButtonStyle base) {
    final disabledColor = this.disabledColor;
    if (disabledColor == null) return base;
    return base.copyWith(
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? disabledColor
            : base.foregroundColor?.resolve(states),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = _ButtonContent(
      label: isLoading ? loadingLabel ?? label : label,
      leading: isLoading ? const _ButtonSpinner() : leading,
    );

    Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: onPressed,
        style: _style(AppButtonStyles.primary),
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: onPressed,
        style: _style(AppButtonStyles.secondary),
        child: child,
      ),
      AppButtonVariant.tertiary => TextButton(
        onPressed: onPressed,
        style: _style(AppButtonStyles.tertiary),
        child: child,
      ),
      AppButtonVariant.destructive => FilledButton(
        onPressed: onPressed,
        style: _style(AppButtonStyles.destructive),
        child: child,
      ),
    };

    if (isLoading) {
      button = Semantics(
        container: true,
        button: true,
        enabled: false,
        liveRegion: true,
        label: loadingLabel ?? label,
        child: ExcludeSemantics(
          child: ExcludeFocus(
            child: IgnorePointer(child: Opacity(opacity: 0.8, child: button)),
          ),
        ),
      );
    }
    return isExpanded
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

/// A square, outlined button that shows only an icon.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;

  /// Also read aloud by screen readers.
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
      style: AppButtonStyles.icon,
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({required this.label, this.leading});

  final String label;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: AppSpacing.xs)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 16,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: DefaultTextStyle.of(context).style.color,
      ),
    );
  }
}
