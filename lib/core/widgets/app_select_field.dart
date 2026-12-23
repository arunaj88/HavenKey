import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_theme.dart';

/// A form field that opens a list of choices (Stitch `select-native`).
///
/// It only displays the choice; [onPressed] opens the picker.
class AppSelectField extends StatefulWidget {
  const AppSelectField({
    required this.label,
    required this.placeholder,
    required this.onPressed,
    this.value,
    this.errorText,
    this.focusNode,
    super.key,
  });

  final String label;

  /// Shown until there is a [value].
  final String placeholder;
  final String? value;
  final String? errorText;
  final FocusNode? focusNode;
  final VoidCallback onPressed;

  @override
  State<AppSelectField> createState() => _AppSelectFieldState();
}

class _AppSelectFieldState extends State<AppSelectField> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final errorText = widget.errorText;
    final hasError = errorText != null;
    final text = widget.value ?? widget.placeholder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The field carries the label for screen readers.
        ExcludeSemantics(
          child: Text(widget.label, style: textTheme.labelMedium),
        ),
        const SizedBox(height: 6),
        Semantics(
          container: true,
          button: true,
          label: widget.label,
          value: text,
          child: InkWell(
            onTap: widget.onPressed,
            focusNode: widget.focusNode,
            onFocusChange: (value) => setState(() => _isFocused = value),
            borderRadius: AppRadius.controlAll,
            splashFactory: NoSplash.splashFactory,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            child: ExcludeSemantics(
              child: InputDecorator(
                isFocused: _isFocused,
                decoration: InputDecoration(
                  enabledBorder: hasError
                      ? AppTheme.inputBorder(AppColors.error)
                      : null,
                  focusedBorder: hasError
                      ? AppTheme.focusedInputBorder(AppColors.error)
                      : null,
                  suffixIconConstraints: const BoxConstraints(),
                  suffixIcon: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: AppSizes.iconMd,
                    ),
                  ),
                ),
                child: Text(text, style: textTheme.bodyMedium),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              errorText,
              style: textTheme.bodySmall?.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }
}
