import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_status_colors.dart';
import '../theme/app_theme.dart';

/// The standard HavenKey form field: a label above an outlined input, with
/// optional helper, success or error text below.
///
/// Works inside a [Form] through [validator]. Use [errorText] for errors that
/// come from elsewhere, such as a provider; it takes priority over [validator].
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.helperText,
    this.errorText,
    this.successText,
    this.prefixIcon,
    this.isPassword = false,
    this.enabled = true,
    this.maxLines = 1,
    this.validator,
    this.autovalidateMode,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    super.key,
  }) : assert(!isPassword || maxLines == 1, 'Password fields are single-line');

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final IconData? prefixIcon;

  /// Hides the text and adds a show/hide button.
  final bool isPassword;
  final bool enabled;
  final int maxLines;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  TextEditingController? _ownController;
  late final String _initialText;
  bool _isObscured = true;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _initialText = _controller.text;
  }

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A FormField is used directly, rather than TextFormField, because the
    // trailing icon depends on whether the field currently has an error.
    return FormField<String>(
      initialValue: _initialText,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.errorText,
      validator: (_) => widget.validator?.call(_controller.text),
      onReset: () => _controller.text = _initialText,
      builder: _buildField,
    );
  }

  Widget _buildField(FormFieldState<String> field) {
    final theme = Theme.of(context);
    final successColor = theme.extension<AppStatusColors>()!.success;
    final errorText = field.errorText;
    final hasError = errorText != null;
    final hasSuccess = !hasError && widget.successText != null;
    final statusColor = hasError
        ? theme.colorScheme.error
        : hasSuccess
        ? successColor
        : null;
    final message = errorText ?? widget.successText ?? widget.helperText;
    final contentColor = widget.enabled
        ? AppColors.textPrimary
        : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The input carries the label for screen readers.
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: theme.textTheme.labelMedium?.copyWith(color: contentColor),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: _controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            maxLines: widget.maxLines,
            obscureText: widget.isPassword && _isObscured,
            enableSuggestions: !widget.isPassword,
            autocorrect: !widget.isPassword,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            inputFormatters: widget.inputFormatters,
            style: theme.textTheme.bodyMedium?.copyWith(color: contentColor),
            onChanged: (value) {
              field.didChange(value);
              widget.onChanged?.call(value);
            },
            onSubmitted: widget.onSubmitted,
            decoration: InputDecoration(
              hintText: widget.hint,
              enabledBorder: statusColor == null
                  ? null
                  : AppTheme.inputBorder(statusColor),
              focusedBorder: hasError
                  ? AppTheme.focusedInputBorder(theme.colorScheme.error)
                  : null,
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Padding(
                      // Material adds a further 4 px after the icon.
                      padding: const EdgeInsets.only(left: 14, right: 2),
                      child: Icon(widget.prefixIcon, size: AppSizes.iconMd),
                    ),
              suffixIcon: _buildSuffix(
                hasError: hasError,
                statusColor: statusColor,
              ),
            ),
          ),
        ),
        // Shown here rather than through InputDecoration, which would indent
        // the message; the design aligns it with the edge of the field.
        if (message != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: hasError,
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: statusColor ?? AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget? _buildSuffix({required bool hasError, Color? statusColor}) {
    if (widget.isPassword) {
      return IconButton(
        tooltip: _isObscured ? 'Show password' : 'Hide password',
        iconSize: AppSizes.iconMd,
        color: AppColors.textSecondary,
        onPressed: widget.enabled
            ? () => setState(() => _isObscured = !_isObscured)
            : null,
        icon: Icon(
          _isObscured
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
        ),
      );
    }
    if (statusColor == null) return null;
    return Icon(
      hasError ? Icons.error_outline : Icons.check_circle_outline,
      size: AppSizes.iconMd,
      color: statusColor,
    );
  }
}
