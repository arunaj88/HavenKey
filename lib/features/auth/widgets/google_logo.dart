import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';

/// The Google "G", drawn from the SVG in the Stitch screens.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size.square(AppSizes.iconSm),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  static const double _viewBox = 24;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _viewBox, size.height / _viewBox);

    final blue = Path()
      ..moveTo(23.745, 12.27)
      ..relativeCubicTo(0, -0.7, -0.06, -1.4, -0.19, -2.07)
      ..lineTo(12, 10.2)
      ..relativeLineTo(0, 4.51)
      ..relativeLineTo(6.6, 0)
      ..relativeCubicTo(-0.29, 1.52, -1.14, 2.82, -2.4, 3.68)
      ..relativeLineTo(0, 3.05)
      ..relativeLineTo(3.88, 0)
      ..relativeCubicTo(2.27, -2.09, 3.665, -5.17, 3.665, -9.17)
      ..close();
    final green = Path()
      ..moveTo(12, 24)
      ..relativeCubicTo(3.24, 0, 5.95, -1.08, 7.93, -2.91)
      ..relativeLineTo(-3.88, -3.05)
      ..relativeCubicTo(-1.08, 0.72, -2.45, 1.16, -4.05, 1.16)
      ..relativeCubicTo(-3.12, 0, -5.77, -2.11, -6.72, -4.96)
      ..lineTo(1.29, 14.24)
      ..relativeLineTo(0, 3.14)
      ..cubicTo(3.26, 21.3, 7.31, 24, 12, 24)
      ..close();
    final yellow = Path()
      ..moveTo(5.28, 14.24)
      ..relativeCubicTo(-0.24, -0.72, -0.38, -1.49, -0.38, -2.24)
      ..relativeCubicTo(0, -0.75, 0.14, -1.52, 0.38, -2.24)
      ..lineTo(5.28, 6.62)
      ..lineTo(1.29, 6.62)
      ..cubicTo(0.47, 8.24, 0, 10.06, 0, 12)
      ..relativeCubicTo(0, 1.94, 0.47, 3.76, 1.29, 5.38)
      ..relativeLineTo(3.99, -3.14)
      ..close();
    final red = Path()
      ..moveTo(12, 4.75)
      ..relativeCubicTo(1.77, 0, 3.35, 0.61, 4.6, 1.8)
      ..relativeLineTo(3.42, -3.42)
      ..cubicTo(17.95, 1.19, 15.24, 0, 12, 0)
      ..cubicTo(7.31, 0, 3.26, 2.7, 1.29, 6.62)
      ..relativeLineTo(3.99, 3.14)
      ..relativeCubicTo(0.95, -2.85, 3.6, -4.96, 6.72, -4.96)
      ..close();

    canvas
      ..drawPath(blue, Paint()..color = const Color(0xFF4285F4))
      ..drawPath(green, Paint()..color = const Color(0xFF34A853))
      ..drawPath(yellow, Paint()..color = const Color(0xFFFBBC05))
      ..drawPath(red, Paint()..color = const Color(0xFFEA4335));
  }

  @override
  bool shouldRepaint(_GoogleLogoPainter oldDelegate) => false;
}
