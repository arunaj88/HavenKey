import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

/// The HavenKey house-and-keyhole mark beside the brand name.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        const AppLogoMark(),
        Flexible(
          child: Text(
            AppConstants.appName,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

/// The logo mark alone: a white house on a navy tile, or the reverse at the
/// larger size used on navy screens.
///
/// Decorative for screen readers; the brand name beside it is what they read.
class AppLogoMark extends StatelessWidget {
  const AppLogoMark({super.key}) : _isLarge = false;

  const AppLogoMark.large({super.key}) : _isLarge = true;

  final bool _isLarge;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _isLarge ? AppColors.surface : AppColors.primary,
        borderRadius: _isLarge ? AppRadius.cardAll : AppRadius.controlAll,
        boxShadow: _isLarge ? AppShadows.sm : null,
      ),
      child: SizedBox.square(
        dimension: _isLarge ? 64 : 36,
        child: Center(
          child: CustomPaint(
            size: Size.square(_isLarge ? 36 : 20),
            painter: _HouseKeyholePainter(
              color: _isLarge ? AppColors.primary : AppColors.onPrimary,
              strokeWidth: _isLarge ? 2.5 : 2.75,
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the logo SVG from the Stitch screens, which uses a 36 x 36 view box.
class _HouseKeyholePainter extends CustomPainter {
  const _HouseKeyholePainter({required this.color, required this.strokeWidth});

  final Color color;

  /// Outline width, in view box units.
  final double strokeWidth;

  static const double _viewBox = 36;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _viewBox, size.height / _viewBox);

    final house = Path()
      ..moveTo(18, 4)
      ..lineTo(5, 14.5)
      ..lineTo(5, 31)
      ..lineTo(13.5, 31)
      ..lineTo(13.5, 22)
      ..lineTo(22.5, 22)
      ..lineTo(22.5, 31)
      ..lineTo(31, 31)
      ..lineTo(31, 14.5)
      ..close();

    canvas
      ..drawPath(
        house,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      )
      ..drawCircle(const Offset(18, 14.5), 2.75, Paint()..color = color)
      ..drawLine(
        const Offset(18, 17.25),
        const Offset(18, 20.5),
        Paint()
          ..strokeWidth = 2.25
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_HouseKeyholePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
