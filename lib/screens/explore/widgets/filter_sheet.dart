import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/price_range.dart';
import 'package:mamyukk/models/sort_option.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/widgets/category_chip.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:provider/provider.dart';

/// Opsi radius yang tersedia pada filter.
const List<double?> _radiusOptions = <double?>[null, 1, 3, 5, 10];

String _radiusLabel(double? value) =>
    value == null ? 'Tanpa batas' : '≤ ${value.toStringAsFixed(0)} km';

/// Bottom sheet filter harga, jarak, dan pengurutan.
Future<void> showExploreFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.scrim,
    builder: (BuildContext sheetContext) => const _FilterSheet(),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late PriceRange _priceRange;
  late SortOption _sort;
  late double? _radius;

  @override
  void initState() {
    super.initState();
    final WarungProvider provider = context.read<WarungProvider>();
    _priceRange = provider.priceRange;
    _sort = provider.sort;
    _radius = provider.radiusKm;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.peach,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('Filter & urutkan', style: AppTextStyles.h2),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _priceRange = PriceRange.all;
                        _sort = SortOption.nearest;
                        _radius = null;
                      });
                    },
                    child: Text(
                      'Reset',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('Kisaran harga', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final PriceRange range in PriceRange.values)
                    FilterChipClay(
                      label: range.label,
                      icon: range.icon,
                      selected: _priceRange == range,
                      onTap: () => setState(() => _priceRange = range),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Jarak maksimal', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final double? radius in _radiusOptions)
                    FilterChipClay(
                      label: _radiusLabel(radius),
                      icon: Icons.social_distance_rounded,
                      selected: _radius == radius,
                      onTap: () => setState(() => _radius = radius),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Urutkan', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final SortOption option in SortOption.values)
                    FilterChipClay(
                      label: option.label,
                      icon: option.icon,
                      selected: _sort == option,
                      onTap: () => setState(() => _sort = option),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              ClayButton(
                label: 'Terapkan filter',
                icon: Icons.check_rounded,
                onPressed: () {
                  final WarungProvider provider = context
                      .read<WarungProvider>();
                  provider
                    ..setPriceRange(_priceRange)
                    ..setSort(_sort)
                    ..setRadius(_radius);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
