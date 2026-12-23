import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_list_card.dart';
import '../widgets/app_metric_card.dart';
import '../widgets/app_text_field.dart';

/// Temporary page for checking the shared components against Stitch.
///
/// Not a product screen. Delete it once the first real screen is routed.
class ComponentPreviewPage extends StatelessWidget {
  const ComponentPreviewPage({super.key});

  static void _noop() {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('${AppConstants.appName} components')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.pageMobile),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                AppCard(child: _Buttons()),
                AppCard(child: _Fields()),
                AppMetricCard(
                  label: 'Net rental yield (FY 2026–27)',
                  value: '₹14,20,000',
                  icon: Icons.account_balance_outlined,
                ),
                AppListCard(
                  title: 'Marine Drive Apartment',
                  subtitle: 'Kochi • View inspection photos & ledger',
                  leading: Text('KV'),
                  onTap: _noop,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppButton(
          label: 'Save property',
          onPressed: ComponentPreviewPage._noop,
        ),
        AppButton(
          label: 'Save property',
          loadingLabel: 'Saving...',
          isLoading: true,
          onPressed: ComponentPreviewPage._noop,
        ),
        AppButton(label: 'Save property', onPressed: null),
        AppButton(
          label: 'Download statement',
          variant: AppButtonVariant.secondary,
          onPressed: ComponentPreviewPage._noop,
        ),
        AppButton(
          label: 'View lease history',
          variant: AppButtonVariant.tertiary,
          onPressed: ComponentPreviewPage._noop,
        ),
        AppButton(
          label: 'Remove property',
          variant: AppButtonVariant.destructive,
          onPressed: ComponentPreviewPage._noop,
        ),
        AppIconButton(
          icon: Icons.close,
          tooltip: 'Close',
          onPressed: ComponentPreviewPage._noop,
        ),
        AppButton(
          label: 'Add property',
          leading: Icon(Icons.add_home_outlined),
          isExpanded: true,
          onPressed: ComponentPreviewPage._noop,
        ),
      ],
    );
  }
}

class _Fields extends StatelessWidget {
  const _Fields();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AppTextField(
          label: 'Owner email',
          hint: 'arjun.menon@example.com',
          helperText: 'Inspection alerts and tax receipts are sent here.',
          prefixIcon: Icons.mail_outline,
        ),
        AppTextField(
          label: 'Account password',
          hint: 'Enter your password',
          helperText: 'Minimum 12 characters with one number and symbol.',
          prefixIcon: Icons.lock_outline,
          isPassword: true,
        ),
        AppTextField(
          label: 'Kerala caretaker phone',
          hint: '98470',
          errorText: 'Enter a valid 10-digit Indian mobile number.',
        ),
        AppTextField(
          label: 'Survey number',
          hint: '412/B-14',
          successText: 'Verified against Ernakulam land registry.',
        ),
        AppTextField(
          label: 'Property ID (locked)',
          hint: 'HK-KL-EKM-0142',
          helperText: 'Assigned automatically on registration.',
          enabled: false,
        ),
      ],
    );
  }
}
