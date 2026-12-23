import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// A small checkbox with a label. Tapping either one toggles it.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        // The checkbox itself takes keyboard focus.
        canRequestFocus: false,
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              AppCheckboxControl(value: value, onChanged: onChanged),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The checkbox alone, for labels that [AppCheckbox] cannot show, such as text
/// with links.
class AppCheckboxControl extends StatelessWidget {
  const AppCheckboxControl({
    required this.value,
    required this.onChanged,
    this.focusNode,
    this.hasError = false,
    this.semanticLabel,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final FocusNode? focusNode;
  final bool hasError;
  final String? semanticLabel;

  static const double _size = 16;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size,
      child: Transform.scale(
        scale: _size / Checkbox.width,
        child: Checkbox(
          value: value,
          onChanged: (value) => onChanged(value ?? false),
          focusNode: focusNode,
          semanticLabel: semanticLabel,
          activeColor: AppColors.primary,
          checkColor: AppColors.onPrimary,
          side: BorderSide(
            color: hasError ? AppColors.error : AppColors.outline,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.xs)),
          ),
          splashRadius: 14,
          overlayColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? AppColors.primary.withValues(alpha: 0.25)
                : Colors.transparent,
          ),
        ),
      ),
    );
  }
}
