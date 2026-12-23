import 'package:flutter/material.dart';

import '../../../core/constants/countries.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_text_field.dart';

/// Opens the searchable country list. Returns null when it is dismissed.
Future<Country?> showCountryPicker(BuildContext context, {Country? selected}) {
  return showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    constraints: const BoxConstraints(maxWidth: AppSizes.contentMaxWidth),
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (context) => _CountryPicker(selected: selected),
  );
}

class _CountryPicker extends StatefulWidget {
  const _CountryPicker({this.selected});

  final Country? selected;

  @override
  State<_CountryPicker> createState() => _CountryPickerState();
}

class _CountryPickerState extends State<_CountryPicker> {
  String _query = '';

  /// Search results, always ending with "Other" so there is a way forward.
  List<Country> get _results => [
    for (final country in Countries.all)
      if (country == Country.other || country.matches(_query)) country,
  ];

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: 0.9,
        // The heading scrolls with the list, so that it cannot crowd out the
        // results on short screens with the keyboard open.
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                onSearch: (value) => setState(() => _query = value),
              ),
            ),
            SliverList.builder(
              itemCount: results.length,
              itemBuilder: (context, index) => _CountryTile(
                country: results[index],
                isSelected: results[index] == widget.selected,
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: AppSpacing.md + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMobile,
        AppSpacing.xs,
        AppSpacing.pageMobile,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Country of Residence',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          AppTextField(
            label: 'Search',
            hint: 'Country name',
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onChanged: onSearch,
          ),
        ],
      ),
    );
  }
}

class _CountryTile extends StatelessWidget {
  const _CountryTile({required this.country, required this.isSelected});

  final Country country;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: () => Navigator.pop(context, country),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMobile,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(
                  child: Text(
                    country.name,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
