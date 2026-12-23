import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../core/theme/app_theme.dart';
import 'auth_header.dart';

/// Page frame for the signed-out forms: brand header at the top, then [form],
/// and [footer] at the bottom.
///
/// Scrolls when the content does not fit, for example above the keyboard.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    required this.form,
    required this.footer,
    this.isFormCentered = true,
    super.key,
  });

  final Widget form;
  final Widget footer;

  /// Centres [form] in the free height. Otherwise it follows the header.
  final bool isFormCentered;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlay,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, viewport) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: viewport.maxHeight,
                    maxWidth: AppSizes.contentMaxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageMobile,
                      AppSpacing.lg,
                      AppSpacing.pageMobile,
                      // The rest of the design's 24 px is inside the footer
                      // link's touch area.
                      AppSpacing.sm,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.lg,
                      children: [
                        if (isFormCentered) ...[
                          const AuthHeader(),
                          form,
                        ] else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: AppSpacing.lg,
                            children: [const AuthHeader(), form],
                          ),
                        footer,
                      ],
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
