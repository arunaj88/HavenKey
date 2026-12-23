import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// Spacing scale (Stitch `gutter-*`, `page-*` and `section`).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double section = 48;

  static const double pageMobile = 16;
  static const double pageDesktop = 32;
}

/// Corner radii.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 6;

  /// Buttons and form fields.
  static const double control = 8;
  static const double md = 10;

  /// Cards and images.
  static const double lg = 12;
  static const double full = 9999;

  static const BorderRadius controlAll = BorderRadius.all(
    Radius.circular(control),
  );
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(lg));
}

/// Fixed component sizes.
abstract final class AppSizes {
  /// Minimum height of buttons and form fields.
  static const double control = 44;
  static const double iconSm = 18;
  static const double iconMd = 20;
  static const double border = 1;
  static const double focusRing = 2;

  /// Widest a single-column mobile layout may grow, for landscape and tablets.
  static const double contentMaxWidth = 448;
}

abstract final class AppShadows {
  /// Stitch `shadow-sm`, the only elevation the design uses.
  static const List<BoxShadow> sm = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 2),
  ];
}

/// Motion tokens.
abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 150);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Duration spinnerRotation = Duration(milliseconds: 800);

  /// Shortest time Splash stays up, so that it never just flickers.
  static const Duration splashMinimum = Duration(seconds: 1);

  /// Longest Splash waits for its own first frame to be displayed.
  static const Duration splashFrameTimeout = Duration(seconds: 3);

  static const Curve standard = Cubic(0.2, 0, 0, 1);
  static const Curve exit = Cubic(0.3, 0, 1, 1);
}
