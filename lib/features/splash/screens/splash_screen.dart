import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';

/// Shown while the app starts, then replaced by Welcome (Stitch "Splash
/// Screen (Mobile)").
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // On a cold launch the first frame can take longer to reach the display
    // than the whole delay below, so count from when Splash is really visible.
    // The timeout is a safeguard: Splash must never get stuck.
    await WidgetsBinding.instance.waitUntilFirstFrameRasterized.timeout(
      AppMotion.splashFrameTimeout,
      onTimeout: () {},
    );
    // Nothing needs loading yet. When something does, such as a saved session,
    // run it alongside this delay with Future.wait, so that it adds no time
    // unless it is slower.
    await Future<void>.delayed(AppMotion.splashMinimum);
    if (!mounted) return;
    // `go` leaves no Splash to go back to; `neglect` also keeps it out of the
    // browser history on web.
    Router.neglect(context, () => context.go(AppRoutes.welcome));
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlayOnDark,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: viewport.maxHeight,
                  minWidth: viewport.maxWidth,
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xl,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Offsets the footer, as in the design.
                      SizedBox(height: AppSpacing.xl),
                      _Brand(),
                      _LoadingFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        const AppLogoMark.large(),
        const SizedBox(height: AppSpacing.md),
        Text(
          AppConstants.appName,
          textAlign: TextAlign.center,
          style: textTheme.headlineLarge?.copyWith(
            color: AppColors.onPrimary,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AppConstants.tagline,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.accent),
        ),
      ],
    );
  }
}

class _LoadingFooter extends StatelessWidget {
  const _LoadingFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.onPrimary,
              // Fainter than in Stitch, where the ring is almost as light as
              // the moving arc and the spinner looks still.
              backgroundColor: AppColors.accent.withValues(alpha: 0.25),
              semanticsLabel: 'Loading ${AppConstants.appName}',
            ),
          ),
          Text(
            AppConstants.descriptor,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}
