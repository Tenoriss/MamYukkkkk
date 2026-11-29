import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/app_snackbar.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/user_profile.dart';
import 'package:mamyukk/models/warung_order.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/order_provider.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/screens/auth/auth_flow.dart';
import 'package:mamyukk/screens/location/widgets/location_options_sheet.dart';
import 'package:mamyukk/screens/main_shell_scope.dart';
import 'package:mamyukk/screens/profile/widgets/profile_tile.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_toggle.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Profil: akun (login/daftar/keluar), pesanan lokal, pengaturan aplikasi.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final AuthProvider auth = context.read<AuthProvider>();
    final ProfileProvider profile = context.read<ProfileProvider>();
    final String initialName = auth.isSignedIn
        ? auth.displayName
        : profile.name;
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) =>
          _EditNameDialog(initialName: initialName),
    );
    if (result == null || result.isEmpty) return;
    if (auth.isSignedIn) {
      await auth.updateName(result);
    }
    await profile.setName(result);
    if (!context.mounted) return;
    showAppSnackBar(context, 'Nama diperbarui.', type: AppSnackType.success);
  }

  @override
  Widget build(BuildContext context) {
    final ProfileProvider profile = context.watch<ProfileProvider>();
    final LocationProvider location = context.watch<LocationProvider>();
    final FavoritesProvider favorites = context.watch<FavoritesProvider>();
    final AuthProvider auth = context.watch<AuthProvider>();
    final OrderProvider orders = context.watch<OrderProvider>();
    final UserProfile user = profile.profile;

    return ScreenBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenX,
            AppSpacing.md,
            AppSpacing.screenX,
            AppSpacing.bottomNavInset,
          ),
          children: <Widget>[
            Text('Profil', style: AppTextStyles.h1),
            Text(
              'Atur data, lokasi, dan preferensi kamu',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.lg),
            _AccountCard(
              auth: auth,
              roleLabel: '${user.roleLabel} · ${AppDefaults.areaLabel}',
              onEditName: () => _editName(context),
            ),
            if (auth.isSignedIn) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              _SectionLabel(
                title: 'Pesanan saya',
                icon: Icons.receipt_long_rounded,
              ),
              ClayCard(
                radius: AppRadius.lg,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < orders.orders.length; i++) ...<Widget>[
                      if (i > 0)
                        const Divider(color: AppColors.hairline, height: 1),
                      _OrderTile(order: orders.orders[i]),
                    ],
                    if (orders.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Text(
                          'Belum ada pesanan. Buka detail warung lalu tekan '
                          '"Pesan makanan".',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.brownSoft,
                            height: 1.45,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(title: 'Lokasi', icon: Icons.my_location_rounded),
            ClayCard(
              radius: AppRadius.lg,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                children: <Widget>[
                  ProfileTile(
                    icon: Icons.place_rounded,
                    title: 'Status lokasi',
                    subtitle:
                        '${location.compactStatusLabel} · ${location.coordinateShortLabel}',
                    onTap: () => showLocationOptionsSheet(context),
                  ),
                  const Divider(color: AppColors.hairline, height: 1),
                  ProfileTile(
                    icon: Icons.gps_fixed_rounded,
                    title: 'Deteksi lokasi otomatis',
                    subtitle:
                        'Ambil posisi GPS saat aplikasi dibuka (bila izin aktif)',
                    trailing: ClayToggle(
                      value: profile.autoLocation,
                      semanticLabel: 'Deteksi lokasi otomatis',
                      onChanged: (bool value) async {
                        await profile.setAutoLocation(value);
                        if (!value || !context.mounted) return;
                        final bool ok = await context
                            .read<LocationProvider>()
                            .requestLocation();
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          ok
                              ? 'Lokasi diperbarui.'
                              : 'Izin lokasi belum aktif, buka pengaturan lokasi.',
                          type: ok
                              ? AppSnackType.success
                              : AppSnackType.warning,
                        );
                      },
                    ),
                  ),
                  const Divider(color: AppColors.hairline, height: 1),
                  ProfileTile(
                    icon: Icons.refresh_rounded,
                    title: 'Perbarui lokasi sekarang',
                    subtitle: 'Minta ulang izin dan baca posisi terbaru',
                    onTap: () async {
                      final bool ok = await context
                          .read<LocationProvider>()
                          .requestLocation();
                      if (!context.mounted) return;
                      showAppSnackBar(
                        context,
                        ok
                            ? 'Lokasi berhasil diperbarui.'
                            : context.read<LocationProvider>().message ??
                                  'Lokasi belum bisa dibaca.',
                        type: ok ? AppSnackType.success : AppSnackType.warning,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(title: 'Preferensi', icon: Icons.tune_rounded),
            ClayCard(
              radius: AppRadius.lg,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                children: <Widget>[
                  ProfileTile(
                    icon: profile.isBegadangLocked
                        ? Icons.lock_clock_rounded
                        : Icons.nightlight_round,
                    title: 'Mode Begadang (21.00 – 04.00)',
                    subtitle: profile.isBegadangLocked
                        ? 'Terkunci di luar jam begadang · baru terbuka pukul 21.00'
                        : 'Terbuka (21.00–04.00) · masuk untuk mengaktifkan mode gelap',
                    onTap: () {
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
                    trailing: ClayToggle(
                      value: profile.begadangMode,
                      semanticLabel: 'Mode Begadang',
                      onChanged: (bool value) async {
                        if (profile.isBegadangLocked) {
                          showAppSnackBar(
                            context,
                            'Mode Begadang terkunci sampai jam 21.00.',
                            type: AppSnackType.info,
                          );
                          return;
                        }
                        await profile.setBegadangMode(value);
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          value
                              ? 'Mode Begadang (tampilan gelap) diaktifkan.'
                              : 'Kembali ke tampilan terang.',
                          type: AppSnackType.info,
                        );
                      },
                    ),
                  ),
                  const Divider(color: AppColors.hairline, height: 1),
                  ProfileTile(
                    icon: Icons.notifications_active_rounded,
                    title: 'Pengingat kuliner',
                    subtitle: 'Preferensi disimpan lokal (notifikasi Fase 2)',
                    trailing: ClayToggle(
                      value: profile.reminder,
                      semanticLabel: 'Pengingat kuliner',
                      onChanged: (bool value) async {
                        await profile.setReminder(value);
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          value
                              ? 'Preferensi pengingat disimpan (belum mengirim notifikasi).'
                              : 'Pengingat dimatikan.',
                          type: AppSnackType.info,
                        );
                      },
                    ),
                  ),
                  const Divider(color: AppColors.hairline, height: 1),
                  ProfileTile(
                    icon: Icons.favorite_rounded,
                    title: 'Favorit saya',
                    subtitle: '${favorites.count} warung tersimpan',
                    onTap: () => MainShellScope.maybeOf(
                      context,
                    )?.selectTab(MainTab.favorites),
                  ),
                  const Divider(color: AppColors.hairline, height: 1),
                  ProfileTile(
                    icon: Icons.add_business_rounded,
                    title: 'Tambah warung',
                    subtitle: 'Isi form untuk menambah warung baru (lokal)',
                    onTap: () => AppNavigation.openAddWarung(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _SectionLabel(title: 'Aplikasi', icon: Icons.info_rounded),
            ClayCard(
              radius: AppRadius.lg,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                children: <Widget>[
                  ProfileTile(
                    icon: Icons.storefront_rounded,
                    title: 'Tentang Mamyukk',
                    subtitle:
                        'Versi ${AppConstants.appVersion} · ${AppConstants.phaseLabel}',
                    onTap: () => AppNavigation.openAbout(context),
                  ),
                  const Divider(color: AppColors.hairline, height: 1),
                  ProfileTile(
                    icon: Icons.slideshow_rounded,
                    title: 'Ulangi onboarding',
                    subtitle: 'Lihat kembali perkenalan fitur Mamyukk',
                    onTap: () async {
                      final bool ok = await showAppConfirmDialog(
                        context,
                        title: 'Ulangi onboarding?',
                        message:
                            'Kamu akan keluar dari Home dan melihat halaman perkenalan lagi.',
                        confirmLabel: 'Mulai ulang',
                      );
                      if (!ok || !context.mounted) return;
                      await profile.resetOnboarding();
                      if (!context.mounted) return;
                      await Navigator.of(context).pushNamedAndRemoveUntil(
                        AppRoutes.onboarding,
                        (Route<dynamic> route) => false,
                      );
                    },
                  ),
                  const Divider(color: AppColors.hairline, height: 1),
                  ProfileTile(
                    icon: Icons.cleaning_services_rounded,
                    title: 'Hapus data lokal',
                    subtitle: 'Favorit, nama, dan preferensi di perangkat ini',
                    danger: true,
                    onTap: () async {
                      final bool ok = await showAppConfirmDialog(
                        context,
                        title: 'Hapus semua data lokal?',
                        message:
                            'Favorit, nama, dan preferensi akan dihapus. Data warung contoh tidak terpengaruh.',
                        confirmLabel: 'Hapus',
                        destructive: true,
                      );
                      if (!ok || !context.mounted) return;
                      await favorites.clear();
                      await orders.clear();
                      await profile.resetAllLocalData();
                      if (!context.mounted) return;
                      showAppSnackBar(
                        context,
                        'Data lokal sudah dihapus.',
                        type: AppSnackType.info,
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const InfoNote(
              text:
                  'Akun, pesanan, dan preferensi masih tersimpan di perangkat '
                  'ini (belum ada server). Jangan pakai password penting.',
            ),
            const SizedBox(height: AppSpacing.md),
            Center(
              child: Text(
                'Dibuat dengan Flutter · ${AppConstants.tagline}',
                style: AppTextStyles.micro.copyWith(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu akun: status masuk/tamu + tombol masuk, daftar, ubah nama, atau keluar.
class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.auth,
    required this.roleLabel,
    required this.onEditName,
  });

  final AuthProvider auth;
  final String roleLabel;
  final VoidCallback onEditName;

  Future<void> _openAuth(BuildContext context, {required bool signUp}) async {
    final bool? done = await Navigator.of(
      context,
    ).pushNamed<bool>(signUp ? AppRoutes.signUp : AppRoutes.login);
    if (done != true || !context.mounted) return;
    await goAfterAuth(context);
  }

  Future<void> _signOut(BuildContext context, {bool guest = false}) async {
    final bool ok = await showAppConfirmDialog(
      context,
      title: guest ? 'Keluar dari mode tamu?' : 'Keluar dari akun?',
      message: guest
          ? 'Kamu akan kembali ke halaman awal (landing) dan bisa memilih '
                'masuk, daftar, atau lanjut sebagai tamu lagi.'
          : 'Kamu akan kembali ke halaman awal. Pesanan yang tersimpan di '
                'perangkat tidak dihapus.',
      confirmLabel: 'Keluar',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await context.read<AuthProvider>().signOut();
    if (!context.mounted) return;
    await Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.landing,
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool signedIn = auth.isSignedIn;
    final String name = signedIn ? auth.displayName : 'Kamu sedang bertamu';
    final String subtitle = signedIn
        ? (auth.account?.email ?? 'Akun lokal')
        : 'Masuk atau daftar untuk bisa memesan makanan';

    return ClayCard(
      radius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (signedIn)
                Container(
                  width: 56,
                  height: 56,
                  decoration: Clay.decoration(
                    color: AppColors.primary,
                    radius: 28,
                    depth: ClayDepth.raised,
                    gradient: const LinearGradient(
                      colors: AppColors.sunsetGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      auth.account?.initials ?? Formatters.initials(name),
                      style: AppTextStyles.h3.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                )
              else
                Container(
                  width: 44,
                  height: 44,
                  decoration: Clay.decoration(
                    color: AppColors.peachSoft,
                    radius: 22,
                    depth: ClayDepth.soft,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 22,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      style: signedIn
                          ? AppTextStyles.h3
                          : AppTextStyles.bodyStrong,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.brownSoft,
                      ),
                    ),
                    if (signedIn) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(roleLabel, style: AppTextStyles.caption),
                    ],
                  ],
                ),
              ),
              if (signedIn) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                ClayButton(
                  label: 'Ubah',
                  icon: Icons.edit_rounded,
                  size: ClayButtonSize.small,
                  variant: ClayButtonVariant.secondary,
                  expand: false,
                  onPressed: onEditName,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (signedIn)
            ClayButton(
              label: 'Keluar',
              icon: Icons.logout_rounded,
              size: ClayButtonSize.small,
              variant: ClayButtonVariant.secondary,
              onPressed: () => _signOut(context),
            )
          else
            Row(
              children: <Widget>[
                Expanded(
                  child: ClayButton(
                    label: 'Masuk',
                    icon: Icons.login_rounded,
                    size: ClayButtonSize.small,
                    onPressed: () => _openAuth(context, signUp: false),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ClayButton(
                    label: 'Daftar',
                    icon: Icons.person_add_alt_1_rounded,
                    size: ClayButtonSize.small,
                    variant: ClayButtonVariant.secondary,
                    onPressed: () => _openAuth(context, signUp: true),
                  ),
                ),
              ],
            ),
          // Tamu juga harus bisa kembali ke landing (mis. mau ganti akun).
          if (!signedIn) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            ClayButton(
              label: 'Keluar dari mode tamu',
              icon: Icons.logout_rounded,
              size: ClayButtonSize.small,
              variant: ClayButtonVariant.ghost,
              onPressed: () => _signOut(context, guest: true),
            ),
          ],
        ],
      ),
    );
  }
}

/// Satu baris riwayat pesanan lokal.
class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final WarungOrder order;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md - 2,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: Clay.decoration(
              color: AppColors.peachSoft,
              radius: AppRadius.sm,
              depth: ClayDepth.soft,
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 18,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  order.warungName,
                  style: AppTextStyles.bodyStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${order.quantityLabel} · ${order.totalLabel} · '
                  '${order.createdAtLabel}',
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Hapus pesanan ${order.warungName}',
            child: IconButton(
              onPressed: () async {
                await context.read<OrderProvider>().remove(order.id);
                if (!context.mounted) return;
                showAppSnackBar(
                  context,
                  'Pesanan dihapus dari riwayat lokal.',
                  type: AppSnackType.info,
                );
              },
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            title.toUpperCase(),
            style: AppTextStyles.micro.copyWith(color: AppColors.brownSoft),
          ),
        ],
      ),
    );
  }
}

/// Dialog ubah nama dengan controller milik dialog itu sendiri
/// (aman dari "controller used after dispose" saat animasi tutup).
class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.background,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      title: Text('Ubah nama', style: AppTextStyles.h3),
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: Clay.inset(radius: AppRadius.md),
        child: TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          cursorColor: AppColors.primary,
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Nama kamu',
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.muted),
            border: InputBorder.none,
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Batal',
            style: AppTextStyles.label.copyWith(color: AppColors.muted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(
            'Simpan',
            style: AppTextStyles.label.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
