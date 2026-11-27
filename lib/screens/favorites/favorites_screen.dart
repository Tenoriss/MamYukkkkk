import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/app_snackbar.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/main_shell_scope.dart';
import 'package:mamyukk/widgets/app_loading.dart';
import 'package:mamyukk/widgets/empty_state.dart';
import 'package:mamyukk/widgets/food_card.dart';
import 'package:mamyukk/widgets/pressable.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Daftar warung favorit (tersimpan di SharedPreferences).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FavoritesProvider favorites = context.watch<FavoritesProvider>();
    final WarungProvider warungs = context.watch<WarungProvider>();
    final List<Warung> items = warungs.byIds(favorites.ids);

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
                AppSpacing.md,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Favoritku', style: AppTextStyles.h1),
                        Text(
                          items.isEmpty
                              ? 'Simpan warung yang kamu suka'
                              : '${items.length} warung tersimpan',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  if (items.isNotEmpty)
                    PressableScale(
                      onTap: () async {
                        final bool ok = await showAppConfirmDialog(
                          context,
                          title: 'Hapus semua favorit?',
                          message:
                              'Seluruh warung di daftar favorit akan dihapus dari perangkat ini.',
                          confirmLabel: 'Hapus',
                          destructive: true,
                        );
                        if (!ok || !context.mounted) return;
                        await favorites.clear();
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          'Semua favorit dihapus.',
                          type: AppSnackType.info,
                        );
                      },
                      child: Text(
                        'Hapus semua',
                        style: AppTextStyles.captionStrong.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: !favorites.isLoaded || warungs.isLoading
                  ? const AppLoading(label: 'Memuat favorit…')
                  : items.isEmpty
                  ? EmptyState(
                      title: 'Belum ada favorit',
                      message:
                          'Ketuk ikon hati pada kartu warung untuk menyimpannya di sini. '
                          'Favorit tersimpan lokal di perangkatmu.',
                      actionLabel: 'Jelajah warung',
                      actionIcon: Icons.explore_rounded,
                      onAction: () => MainShellScope.maybeOf(
                        context,
                      )?.selectTab(MainTab.explore),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenX,
                        0,
                        AppSpacing.screenX,
                        AppSpacing.bottomNavInset,
                      ),
                      itemCount: items.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Warung warung = items[index];
                        return Dismissible(
                          key: ValueKey<String>('fav-${warung.id}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(
                              right: AppSpacing.xxl,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: BorderRadius.circular(
                                AppRadius.lg - 4,
                              ),
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.white,
                            ),
                          ),
                          onDismissed: (_) {
                            favorites.remove(warung.id);
                            showAppSnackBar(
                              context,
                              '${warung.name} dihapus dari favorit.',
                              type: AppSnackType.info,
                            );
                          },
                          child: FoodCard(
                            warung: warung,
                            onTap: () =>
                                AppNavigation.openWarungDetail(context, warung),
                          ),
                        );
                      },
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
