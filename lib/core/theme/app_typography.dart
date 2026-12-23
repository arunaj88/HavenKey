import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type scale from the HavenKey Stitch design system (Inter throughout).
///
/// The styles carry no colour, so they inherit it from their context.
///
/// Inter is bundled as one variable font, so its weight comes from
/// `fontVariations`; `fontWeight` is kept for the fallback font. To change a
/// weight, use another token rather than `copyWith(fontWeight: ...)`.
abstract final class AppTypography {
  static const String fontFamily = 'Inter';

  static const TextStyle displayLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    height: 48 / 40,
    letterSpacing: -0.75,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle displayLgMobile = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 36 / 28,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle headlineLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 40 / 32,
    letterSpacing: -0.5,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle headlineMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 32 / 24,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle headlineSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    height: 28 / 20,
    letterSpacing: -0.2,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle titleLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    height: 26 / 18,
    letterSpacing: -0.1,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle titleMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle bodySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    height: 18 / 13,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation('wght', 400)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle labelLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle labelMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
    leadingDistribution: TextLeadingDistribution.even,
  );
  static const TextStyle labelSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.4,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// The scale mapped onto Material's slots. Material has more slots than the
  /// design, so `displaySmall` and `titleSmall` repeat the nearest style.
  static final TextTheme textTheme =
      const TextTheme(
        displayLarge: displayLg,
        displayMedium: displayLgMobile,
        displaySmall: displayLgMobile,
        headlineLarge: headlineLg,
        headlineMedium: headlineMd,
        headlineSmall: headlineSm,
        titleLarge: titleLg,
        titleMedium: titleMd,
        titleSmall: labelLg,
        bodyLarge: bodyLg,
        bodyMedium: bodyMd,
        bodySmall: bodySm,
        labelLarge: labelLg,
        labelMedium: labelMd,
        labelSmall: labelSm,
      ).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      );
}
