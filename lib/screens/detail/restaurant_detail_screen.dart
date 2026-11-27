import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/app_snackbar.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/providers/shell_provider.dart';
import 'package:mamyukk/screens/detail/widgets/detail_info_row.dart';
import 'package:mamyukk/screens/detail/widgets/warung_location_card.dart';
import 'package:mamyukk/screens/main_shell_scope.dart';
import 'package:mamyukk/services/maps_launcher.dart';
import 'package:mamyukk/widgets/badges.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/warung_image.dart';
import 'package:provider/provider.dart';

/// Detail warung: foto, info lengkap, favorit, dan petunjuk arah.
class RestaurantDetailScreen extends StatelessWidget {
  const RestaurantDetailScreen({required this.warung, super.key});

  final Warung warung;

  Future<void> _openDirections(BuildContext context) async {
    final MapsLaunchResult result = await MapsLauncher.openDirections(warung);
    if (result == MapsLaunchResult.opened || !context.mounted) return;
    showAppSnackBar(
      context,
      'Petunjuk arah gagal dibuka. Cek aplikasi peta kamu.',
      type: AppSnackType.error,
    );
  }

  /// Membuka pin warung di Google Maps (aplikasi eksternal).
  Future<void> _openExternalMap(BuildContext context) async {
    final MapsLaunchResult result = await MapsLauncher.openPin(warung);
    if (result == MapsLaunchResult.opened || !context.mounted) return;
    showAppSnackBar(
      context,
      'Google Maps tidak bisa dibuka di perangkat ini.',
      type: AppSnackType.error,
    );
  }

  /// Fitur Pesan dikunci untuk pengguna yang belum masuk/daftar.
  Future<void> _openOrder(BuildContext context, Warung warung) async {
    if (!context.read<AuthProvider>().isSignedIn) {
      final bool? signedIn = await Navigator.of(
        context,
      ).pushNamed<bool>(AppRoutes.login);
      if (!context.mounted) return;
      if (signedIn != true) {
        showAppSnackBar(
          context,
          'Masuk atau daftar dulu untuk memesan ya.',
          type: AppSnackType.info,
        );
        return;
      }
    }
    if (!context.mounted) return;
    await Navigator.of(
      context,
    ).pushNamed<void>(AppRoutes.order, arguments: warung);
  }

  /// Pindah ke tab Peta dengan warung ini terpilih.
  void _showOnMap(BuildContext context) {
    context.read<WarungProvider>().focusOnMap(warung.id);
    context.read<ShellProvider>().selectTab(MainTab.map);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final Warung current =
        context.watch<WarungProvider>().byId(warung.id) ?? warung;
    final FavoritesProvider favorites = context.watch<FavoritesProvider>();
    final AuthProvider auth = context.watch<AuthProvider>();
    final bool signedIn = auth.isSignedIn;
    final bool isFavorite = favorites.isFavorite(current.id);
    final bool isOpen = current.isOpenNow;
    final double topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 320,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                WarungImage(warung: current, cacheWidth: 800),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Color(0x66000000),
                        Color(0x00000000),
                        Color(0x1A46352D),
                      ],
                      stops: <double>[0, 0.45, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
          ListView(
            padding: EdgeInsets.only(top: 288, bottom: AppSpacing.xxl),
            children: <Widget>[
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenX,
                  AppSpacing.xl,
                  AppSpacing.screenX,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(current.name, style: AppTextStyles.h1),
                              const SizedBox(height: 4),
                              Row(
                                children: <Widget>[
                                  Text(
                                    current.categoryLabel,
                                    style: AppTextStyles.captionStrong,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  RatingLabel(
                                    rating: current.rating,
                                    reviewCount: current.reviewCount,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  OpenStatusBadge(isOpen: isOpen),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        if (current.hasDistance)
                          DistanceChip(label: current.distanceLabel),
                        DistanceChip(
                          label: Formatters.priceRange(
                            current.priceMin,
                            current.priceMax,
                          ),
                          icon: Icons.payments_rounded,
                          background: AppColors.mintSoft,
                          foreground: AppColors.brown,
                        ),
                        if (current.studentFriendly)
                          const DistanceChip(
                            label: 'Ramah mahasiswa',
                            icon: Icons.school_rounded,
                            background: AppColors.butterSoft,
                            foreground: AppColors.brown,
                          ),
                        if (current.isLocalDraft)
                          const DistanceChip(
                            label: 'Draft lokal',
                            icon: Icons.edit_note_rounded,
                            background: AppColors.peachSoft,
                            foreground: AppColors.brown,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ClayCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      radius: AppRadius.md,
                      child: DetailInfoRow(
                        icon: Icons.place_rounded,
                        label: 'Alamat',
                        value: current.address,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: ClayCard(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            radius: AppRadius.md,
                            child: DetailInfoRow(
                              icon: Icons.schedule_rounded,
                              label: 'Jam buka',
                              value:
                                  Formatters.clockLabel(current.openTime) ==
                                      Formatters.clockLabel(current.closeTime)
                                  ? '24 jam'
                                  : current.hoursLabel,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text('Lokasi pada peta', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    WarungLocationCard(
                      warung: current,
                      onOpenExternal: () => _openExternalMap(context),
                      onShowOnMap: () => _showOnMap(context),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    Text('Tentang warung', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    Text(current.description, style: AppTextStyles.body),
                    if (current.tags.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          for (final String tag in current.tags)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.hairline),
                              ),
                              child: Text(
                                '#$tag',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.brownSoft,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xxl),
                    Text('Kisaran harga', style: AppTextStyles.h3),
                    const SizedBox(height: AppSpacing.sm),
                    ClayCard(
                      radius: AppRadius.md,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      color: AppColors.peachSoft,
                      depth: ClayDepth.flat,
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.restaurant_menu_rounded,
                            size: 18,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Sekitar ${Formatters.priceRange(current.priceMin, current.priceMax)} per orang',
                              style: AppTextStyles.bodyStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    const InfoNote(
                      text:
                          'Informasi warung ini masih data contoh (mock) dan belum diverifikasi. '
                          'Harga & jam buka bisa berubah.',
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ClayButton(
                      label: signedIn ? 'Pesan makanan' : 'Masuk untuk pesan',
                      icon: signedIn
                          ? Icons.shopping_bag_rounded
                          : Icons.lock_outline_rounded,
                      onPressed: () => _openOrder(context, current),
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    ClayButton(
                      label: 'Petunjuk arah',
                      icon: Icons.directions_rounded,
                      onPressed: () => _openDirections(context),
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    ClayButton(
                      label: isFavorite
                          ? 'Tersimpan di favorit'
                          : 'Simpan ke favorit',
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      variant: isFavorite
                          ? ClayButtonVariant.mint
                          : ClayButtonVariant.secondary,
                      onPressed: () async {
                        final bool added = await favorites.toggle(current.id);
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          added
                              ? '${current.name} masuk favorit.'
                              : '${current.name} dihapus dari favorit.',
                          type: added
                              ? AppSnackType.success
                              : AppSnackType.info,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: Text(
                        'ID ${current.id} · ${current.latitude.toStringAsFixed(4)}, '
                        '${current.longitude.toStringAsFixed(4)}',
                        style: AppTextStyles.micro.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: topInset + AppSpacing.sm,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            child: Row(
              children: <Widget>[
                ClayIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).maybePop(),
                  tooltip: 'Kembali',
                ),
                const Spacer(),
                ClayIconButton(
                  icon: isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  background: isFavorite ? AppColors.peach : AppColors.white,
                  iconColor: isFavorite
                      ? AppColors.primaryDark
                      : AppColors.brown,
                  tooltip: isFavorite
                      ? 'Hapus dari favorit'
                      : 'Simpan ke favorit',
                  onTap: () async {
                    final bool added = await favorites.toggle(current.id);
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      added
                          ? '${current.name} masuk favorit.'
                          : '${current.name} dihapus dari favorit.',
                      type: added ? AppSnackType.success : AppSnackType.info,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
