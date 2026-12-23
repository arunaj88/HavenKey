import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_button_styles.dart';
import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_status_colors.dart';
import 'app_typography.dart';
import 'focus_ring_input_border.dart';

/// Builds Material themes from the HavenKey design tokens.
abstract final class AppTheme {
  /// Transparent status bar with dark icons, for light screens.
  ///
  /// App bars apply it through the theme. A screen without an app bar needs an
  /// `AnnotatedRegion<SystemUiOverlayStyle>`.
  static final SystemUiOverlayStyle systemOverlay = SystemUiOverlayStyle.dark
      .copyWith(
        statusBarColor: Colors.transparent,
        systemStatusBarContrastEnforced: false,
      );

  /// Light icons for navy screens, with a matching navigation bar.
  static final SystemUiOverlayStyle systemOverlayOnDark = SystemUiOverlayStyle
      .light
      .copyWith(
        systemNavigationBarColor: AppColors.primary,
        statusBarColor: Colors.transparent,
        systemStatusBarContrastEnforced: false,
      );

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    // Keeps control heights identical on phones, web and desktop.
    visualDensity: VisualDensity.standard,
    colorScheme: _lightScheme,
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: AppTypography.fontFamily,
    textTheme: AppTypography.textTheme,
    extensions: const [AppStatusColors.light],
    iconTheme: const IconThemeData(
      color: AppColors.textSecondary,
      size: AppSizes.iconMd,
    ),
    appBarTheme: AppBarTheme(
      systemOverlayStyle: systemOverlay,
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppTypography.titleLg.copyWith(
        color: AppColors.textPrimary,
      ),
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: AppSizes.border,
      space: AppSizes.border,
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: BorderSide(color: AppColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: AppButtonStyles.primary),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: AppButtonStyles.secondary,
    ),
    textButtonTheme: TextButtonThemeData(style: AppButtonStyles.tertiary),
    inputDecorationTheme: _inputTheme,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.primary.withValues(alpha: 0.2),
      selectionHandleColor: AppColors.primary,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: AppTypography.bodyMd.copyWith(color: AppColors.surface),
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.controlAll),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.primaryContainer,
    ),
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.primary,
    onPrimary: AppColors.onPrimary,
    primaryContainer: AppColors.primaryContainer,
    onPrimaryContainer: AppColors.onPrimaryContainer,
    secondary: AppColors.secondary,
    onSecondary: AppColors.onSecondary,
    secondaryContainer: AppColors.secondaryContainer,
    onSecondaryContainer: AppColors.onSecondaryContainer,
    // The design has no third brand colour, so tertiary follows secondary.
    tertiary: AppColors.secondary,
    onTertiary: AppColors.onSecondary,
    tertiaryContainer: AppColors.secondaryContainer,
    onTertiaryContainer: AppColors.onSecondaryContainer,
    error: AppColors.error,
    onError: AppColors.onError,
    errorContainer: AppColors.errorContainer,
    onErrorContainer: AppColors.onErrorContainer,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.onSurfaceVariant,
    surfaceContainerLowest: AppColors.surface,
    surfaceContainerLow: AppColors.surface,
    surfaceContainer: AppColors.canvas,
    surfaceContainerHigh: AppColors.canvas,
    surfaceContainerHighest: AppColors.surfaceVariant,
    surfaceTint: Colors.transparent,
    outline: AppColors.outline,
    outlineVariant: AppColors.border,
  );

  static final InputDecorationTheme _inputTheme = InputDecorationTheme(
    filled: true,
    fillColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.disabled)
          ? AppColors.canvas
          : AppColors.surface,
    ),
    hoverColor: Colors.transparent,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    constraints: const BoxConstraints(minHeight: AppSizes.control),
    hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
    helperStyle: AppTypography.bodySm.copyWith(color: AppColors.textSecondary),
    errorStyle: AppTypography.bodySm.copyWith(color: AppColors.error),
    prefixIconColor: AppColors.textSecondary,
    suffixIconColor: AppColors.textSecondary,
    prefixIconConstraints: const BoxConstraints(),
    suffixIconConstraints: const BoxConstraints.tightFor(
      width: AppSizes.control,
      height: AppSizes.control,
    ),
    border: inputBorder(AppColors.inputBorder),
    enabledBorder: inputBorder(AppColors.inputBorder),
    disabledBorder: inputBorder(AppColors.border),
    errorBorder: inputBorder(AppColors.error),
    focusedBorder: focusedInputBorder(AppColors.primary),
    focusedErrorBorder: focusedInputBorder(AppColors.error),
  );

  static OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
    gapPadding: 0,
    borderRadius: AppRadius.controlAll,
    borderSide: BorderSide(color: color),
  );

  static OutlineInputBorder focusedInputBorder(Color color) =>
      FocusRingInputBorder(
        gapPadding: 0,
        ringColor: color.withValues(alpha: 0.2),
        borderRadius: AppRadius.controlAll,
        borderSide: BorderSide(color: color),
      );
}
