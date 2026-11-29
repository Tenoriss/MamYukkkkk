import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/home/widgets/begadang_banner.dart';
import 'package:mamyukk/screens/home/widgets/home_header.dart';
import 'package:mamyukk/screens/home/widgets/home_sections.dart';
import 'package:mamyukk/screens/home/widgets/tanggal_tua_banner.dart';
import 'package:mamyukk/screens/main_shell_scope.dart';
import 'package:mamyukk/widgets/app_loading.dart';
import 'package:mamyukk/widgets/app_snackbar.dart';
import 'package:mamyukk/widgets/category_chip.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/pressable.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:mamyukk/widgets/section_header.dart';
import 'package:provider/provider.dart';

/// Homepage: sapaan, lokasi, search, kategori, terdekat, rekomendasi, hemat.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openTab(int index) {
    MainShellScope.maybeOf(context)?.selectTab(index);
  }

  void _search(String query) {
    context.read<WarungProvider>().setQuery(query);
    _openTab(MainTab.explore);
  }

  /// Tarik-untuk-menyegarkan: muat ulang data + perbarui posisi bila izin ada.
  Future<void> _refresh() async {
    final LocationProvider location = context.read<LocationProvider>();
    final WarungProvider warungs = context.read<WarungProvider>();
    if (location.isGranted) {
      await location.requestLocation();
    }
    await warungs.load();
  }

  void _openCategory(FoodCategory category) {
    context.read<WarungProvider>().setCategory(category);
    _openTab(MainTab.explore);
  }

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();

    return ScreenBackground(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.white,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(
              bottom: AppSpacing.bottomNavInset + 8,
            ),
            children: <Widget>[
              HomeHeader(
                searchController: _searchController,
                onSearchSubmitted: _search,
                onOpenProfile: () => _openTab(MainTab.profile),
              ),
              const SizedBox(height: AppSpacing.lg),
              _Padded(
                child: _QuickActions(
                  onOpenMap: () => _openTab(MainTab.map),
                  onOpenFavorites: () => _openTab(MainTab.favorites),
                  onAddWarung: () => AppNavigation.openAddWarung(context),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (provider.status == WarungLoadStatus.error)
                _Padded(
                  child: AppErrorState(
                    message: provider.errorMessage ?? 'Terjadi kesalahan.',
                    onRetry: provider.load,
                  ),
                )
              else ...<Widget>[
                _Padded(
                  child: SectionHeader(
                    title: 'Kategori',
                    subtitle: 'Pilih sesuai selera',
                    actionLabel: 'Jelajah',
                    onAction: () => _openTab(MainTab.explore),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenX,
                    ),
                    itemCount: FoodCategory.filters.length,
                    clipBehavior: Clip.none,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm + 2),
                    itemBuilder: (BuildContext context, int index) {
                      final FoodCategory category = FoodCategory.filters[index];
                      return CategoryChip(
                        category: category,
                        selected: provider.category == category,
                        onTap: () => _openCategory(category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _Padded(
                  child: TanggalTuaBanner(
                    onTap: () => AppNavigation.openBudgetMode(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _Padded(
                  child: BegadangBanner(
                    onTap: () {
                      final ProfileProvider profile =
                          context.read<ProfileProvider>();
                      if (profile.isBegadangLocked) {
                        showAppSnackBar(
                          context,
                          'Mode Begadang masih terkunci. Baru terbuka pada jam 21.00 – 04.00 pagi.',
                          type: AppSnackType.info,
                        );
                        return;
                      }
                      profile.setBegadangMode(true);
                      AppNavigation.openBegadangMode(context);
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _Padded(
                  child: NearbySection(
                    onSeeAll: () => _openTab(MainTab.explore),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _Padded(
                  child: RecommendedRail(
                    onSeeAll: () => _openTab(MainTab.explore),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const _Padded(child: BudgetRail(maxPrice: 12000)),
                const SizedBox(height: AppSpacing.xl),
                const _Padded(child: HomeFooter()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenX),
      child: child,
    );
  }
}

/// Tiga aksi cepat: peta, favorit, tambah warung.
class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onOpenMap,
    required this.onOpenFavorites,
    required this.onAddWarung,
  });

  final VoidCallback onOpenMap;
  final VoidCallback onOpenFavorites;
  final VoidCallback onAddWarung;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _QuickAction(
            icon: Icons.map_rounded,
            label: 'Peta warung',
            tint: AppColors.mint,
            onTap: onOpenMap,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _QuickAction(
            icon: Icons.favorite_rounded,
            label: 'Favoritku',
            tint: AppColors.peach,
            onTap: onOpenFavorites,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _QuickAction(
            icon: Icons.add_rounded,
            label: 'Tambah',
            tint: AppColors.butter,
            onTap: onAddWarung,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: PressableScale(
        onTap: onTap,
        child: ClayCard(
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.md,
            horizontal: AppSpacing.sm,
          ),
          radius: AppRadius.md,
          child: Column(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: Clay.decoration(
                  color: tint,
                  radius: AppRadius.xs + 2,
                  depth: ClayDepth.soft,
                ),
                child: Icon(icon, size: 18, color: AppColors.brown),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.captionStrong.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
