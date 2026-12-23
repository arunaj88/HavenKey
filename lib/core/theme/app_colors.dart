import 'package:flutter/painting.dart';

/// Colour tokens from the HavenKey Stitch design system.
///
/// Stitch lists some colours under two names (for example `navy-blue` and
/// `primary`). Each is defined once here, under its semantic name.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF243B64);
  static const Color primaryHover = Color(0xFF183058);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFD9E3F0);
  static const Color onPrimaryContainer = Color(0xFF183058);
  static const Color secondary = Color(0xFF365A89);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFEBF1FF);
  static const Color onSecondaryContainer = Color(0xFF001C3A);
  static const Color accent = Color(0xFFD9E3F0);

  // Surfaces
  static const Color canvas = Color(0xFFF5F6F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF2F0F4);

  // Text
  static const Color textPrimary = Color(0xFF202938);

  /// Use on white surfaces. On [canvas], prefer [onSurfaceVariant]: this
  /// colour falls just short of the 4.5:1 contrast minimum there.
  static const Color textSecondary = Color(0xFF687386);
  static const Color onSurfaceVariant = Color(0xFF5C5E66);

  // Lines
  static const Color border = Color(0xFFE2E6EC);
  static const Color outline = Color(0xFFCBD2DC);

  /// Resting border of form fields. Separate from [border] so that field
  /// contrast can be raised without changing cards and dividers.
  static const Color inputBorder = border;

  // Status
  static const Color success = Color(0xFF248653);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFE8F5EE);
  static const Color onSuccessContainer = Color(0xFF00391E);
  static const Color warning = Color(0xFFB45309);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF451A03);
  static const Color error = Color(0xFFD14343);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFEDEB);
  static const Color onErrorContainer = Color(0xFF68000C);
}
