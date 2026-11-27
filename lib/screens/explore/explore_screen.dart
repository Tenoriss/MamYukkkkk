import 'dart:async';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/sort_option.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/explore/widgets/filter_sheet.dart';
import 'package:mamyukk/widgets/app_loading.dart';
import 'package:mamyukk/widgets/category_chip.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/empty_state.dart';
import 'package:mamyukk/widgets/food_card.dart';
import 'package:mamyukk/widgets/pressable.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:mamyukk/widgets/search_field.dart';
import 'package:provider/provider.dart';

/// Explore: pencarian, filter kategori/harga, dan sorting jarak.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  WarungProvider? _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<WarungProvider>()
      ..addListener(_syncQueryFromProvider);
    _searchController.text = _provider!.query;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _provider?.removeListener(_syncQueryFromProvider);
    _searchController.dispose();
    super.dispose();
  }

  /// Menjaga input search tetap sinkron bila query diubah dari Home.
  void _syncQueryFromProvider() {
    final WarungProvider? provider = _provider;
    if (provider == null) return;
    if (provider.query != _searchController.text) {
      _searchController.text = provider.query;
      _searchController.selection = TextSelection.collapsed(
        offset: _searchController.text.length,
      );
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      _provider?.setQuery(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();

    return ScreenBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenX,
                AppSpacing.md,
                AppSpacing.screenX,
                0,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Jelajahi', style: AppTextStyles.h1),
                        Text(
                          provider.origin == null
                              ? 'Aktifkan lokasi untuk urut jarak'
                              : 'Urut dari titik lokasi kamu',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  ClayIconButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Tambah warung',
                    background: AppColors.butter,
                    onTap: () => AppNavigation.openAddWarung(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md + 2),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenX,
              ),
              child: AppSearchField(
                controller: _searchController,
                onChanged: _onQueryChanged,
                onSubmitted: (String value) => _provider?.setQuery(value),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenX,
                ),
                itemCount: FoodCategory.values.length,
                clipBehavior: Clip.none,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int index) {
                  final FoodCategory category = FoodCategory.values[index];
                  return CategoryChip(
                    category: category,
                    compact: true,
                    selected: provider.category == category,
                    onTap: () => provider.setCategory(category),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenX,
              ),
              child: _Toolbar(
                sort: provider.sort,
                onSort: provider.setSort,
                activeFilters: provider.activeFilterCount,
                onOpenFilter: () => showExploreFilterSheet(context),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(child: _ResultList(provider: provider)),
          ],
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.sort,
    required this.onSort,
    required this.activeFilters,
    required this.onOpenFilter,
  });

  final SortOption sort;
  final ValueChanged<SortOption> onSort;
  final int activeFilters;
  final VoidCallback onOpenFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: SortOption.values.length,
              // Clip.hardEdge: strip ikut terpotong di tepi viewport sehingga
              // chip tidak menimpa tombol "Filter" di sebelahnya.
              clipBehavior: Clip.hardEdge,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (BuildContext context, int index) {
                final SortOption option = SortOption.values[index];
                return FilterChipClay(
                  label: option.label,
                  icon: option.icon,
                  selected: sort == option,
                  onTap: () => onSort(option),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        PressableScale(
          onTap: onOpenFilter,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: activeFilters > 0 ? AppColors.primary : AppColors.white,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: AppColors.clayShadowSoft,
                  offset: Offset(0, 4),
                  blurRadius: 10,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.tune_rounded,
                  size: 15,
                  color: activeFilters > 0 ? AppColors.white : AppColors.brown,
                ),
                const SizedBox(width: 6),
                // Label tetap "Filter" agar lebar tombol tidak berubah saat
                // filter aktif (mencegah rail sorting "melompat").
                Text(
                  'Filter',
                  style: AppTextStyles.captionStrong.copyWith(
                    color: activeFilters > 0
                        ? AppColors.white
                        : AppColors.brown,
                  ),
                ),
                if (activeFilters > 0) ...<Widget>[
                  const SizedBox(width: 6),
                  Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.butter,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$activeFilters',
                      style: AppTextStyles.micro.copyWith(
                        color: AppColors.brown,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultList extends StatelessWidget {
  const _ResultList({required this.provider});

  final WarungProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
        children: const <Widget>[
          SkeletonCard(),
          SkeletonCard(),
          SkeletonCard(),
          SkeletonCard(),
        ],
      );
    }

    if (provider.status == WarungLoadStatus.error) {
      return AppErrorState(
        message: provider.errorMessage ?? 'Gagal memuat data.',
        onRetry: provider.load,
      );
    }

    final List<Warung> results = provider.results;

    if (results.isEmpty) {
      return EmptyState(
        title: 'Belum ada yang cocok',
        message:
            'Coba kata kunci lain, ubah filter harga, atau perluas jarak pencarian.',
        actionLabel: 'Reset filter',
        actionIcon: Icons.refresh_rounded,
        onAction: () => provider.resetFilters(),
      );
    }

    final bool filtered = provider.hasActiveFilter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
          child: Row(
            children: <Widget>[
              Text(
                '${provider.resultCount} warung ditemukan',
                style: AppTextStyles.captionStrong,
              ),
              const Spacer(),
              if (filtered)
                PressableScale(
                  onTap: () => provider.resetFilters(),
                  child: Text(
                    'Reset',
                    style: AppTextStyles.captionStrong.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenX,
              0,
              AppSpacing.screenX,
              AppSpacing.bottomNavInset,
            ),
            itemCount: results.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (BuildContext context, int index) {
              final Warung result = results[index];
              return FoodCard(
                warung: result,
                onTap: () => AppNavigation.openWarungDetail(context, result),
              );
            },
          ),
        ),
      ],
    );
  }
}
