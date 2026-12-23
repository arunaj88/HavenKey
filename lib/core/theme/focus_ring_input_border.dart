import 'package:flutter/material.dart';

import 'app_dimensions.dart';

/// An outlined field border with a soft ring around it, matching the focused
/// field in the Stitch designs.
class FocusRingInputBorder extends OutlineInputBorder {
  const FocusRingInputBorder({
    required this.ringColor,
    super.borderSide,
    super.borderRadius,
    super.gapPadding,
  });

  final Color ringColor;

  @override
  FocusRingInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) {
    return FocusRingInputBorder(
      ringColor: ringColor,
      borderSide: borderSide ?? this.borderSide,
      borderRadius: borderRadius ?? this.borderRadius,
      gapPadding: gapPadding ?? this.gapPadding,
    );
  }

  // Without this, Flutter's border animation would end on a plain
  // OutlineInputBorder and the ring would never be painted.
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is! OutlineInputBorder) return super.lerpFrom(a, t);
    final fromRing = a is FocusRingInputBorder
        ? a.ringColor
        : ringColor.withValues(alpha: 0);
    return FocusRingInputBorder(
      ringColor: Color.lerp(fromRing, ringColor, t)!,
      borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
      borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
      gapPadding: gapPadding,
    );
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.focusRing
      ..color = ringColor;
    canvas.drawRRect(
      borderRadius.toRRect(rect).inflate(AppSizes.focusRing / 2),
      ring,
    );
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is FocusRingInputBorder &&
      other.ringColor == ringColor;

  @override
  int get hashCode => Object.hash(super.hashCode, ringColor);
}
