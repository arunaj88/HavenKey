import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_button.dart';
import '../widgets/auth_header.dart';
import '../widgets/tagline_footer.dart';

/// The first screen a signed-out visitor sees (Stitch "Welcome Screen
/// (Mobile)").
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // There is no app bar to set this.
      value: AppTheme.systemOverlay,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) => SingleChildScrollView(
              // Fills tall screens, as in the design, and scrolls when the
              // content does not fit.
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: viewport.maxHeight,
                      maxWidth: AppSizes.contentMaxWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageMobile,
                        vertical: AppSpacing.lg,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.lg,
                        children: [
                          const AuthHeader(),
                          _MainContent(viewportHeight: viewport.maxHeight),
                          const TaglineFooter(),
                        ],
                      ),
                    ),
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

class _MainContent extends StatelessWidget {
  const _MainContent({required this.viewportHeight});

  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PropertyPhoto(viewportHeight: viewportHeight),
        const SizedBox(height: AppSpacing.lg),
        const _Introduction(),
        const SizedBox(height: AppSpacing.xl),
        const _Actions(),
      ],
    );
  }
}

class _PropertyPhoto extends StatelessWidget {
  const _PropertyPhoto({required this.viewportHeight});

  final double viewportHeight;

  static const double _designHeight = 224;
  static const double _minHeight = 160;

  @override
  Widget build(BuildContext context) {
    return Container(
      // The design height, reduced on short phones to keep both buttons in
      // view.
      height: (viewportHeight * 0.3).clamp(_minHeight, _designHeight),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        borderRadius: AppRadius.cardAll,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: AppRadius.cardAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Image.asset(
        AppAssets.keralaVilla,
        fit: BoxFit.cover,
        semanticLabel:
            'Kerala villa with a terracotta tiled roof, verandah pillars and '
            'a palm garden',
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.home_outlined, size: AppSizes.control),
        ),
      ),
    );
  }
}

class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // A no-break space keeps the design's line break on wider phones, instead
    // of leaving "Anywhere." alone on a line. At large text sizes the pair is
    // too wide for one line, so it must be allowed to break.
    final isLargeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final space = isLargeText ? ' ' : '\u00A0';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Your Property, Managed from${space}Anywhere.',
            style: textTheme.displayMedium,
          ),
        ),
        Text(
          'Stay connected to your property in Kerala, wherever life takes '
          'you. Manage property information, maintenance and services from '
          'one place.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    return Column(
      // On phones each 44 px button has a 48 px touch area, so 8 px here
      // gives the design's 12 px visible gap.
      spacing: AppSpacing.xs,
      children: [
        AppButton(
          label: 'Get Started',
          isExpanded: true,
          onPressed: () => context.go(AppRoutes.registration),
        ),
        AppButton(
          label: 'Sign In',
          variant: AppButtonVariant.secondary,
          isExpanded: true,
          onPressed: () => context.go(AppRoutes.login),
        ),
      ],
    );
  }
}
