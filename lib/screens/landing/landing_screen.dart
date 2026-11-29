import 'package:mamyukk/core/config/app_config.dart';
import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/screens/auth/auth_flow.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Landing page: halaman pertama setelah splash.
///
/// Pengguna bisa memilih **Masuk**, **Buat akun**, atau (bila diizinkan)
/// **Lanjut sebagai tamu**. Memesan makanan selalu butuh akun.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  Future<void> _openAuth(BuildContext context, {required bool signUp}) async {
    final bool? done = await Navigator.of(
      context,
    ).pushNamed<bool>(signUp ? AppRoutes.signUp : AppRoutes.login);
    if (done != true || !context.mounted) return;
    await goAfterAuth(context);
  }

  Future<void> _continueAsGuest(BuildContext context) async {
    final AuthProvider auth = context.read<AuthProvider>();
    await auth.continueAsGuest();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenBackground(
        gradientColors: const <Color>[Color(0xFFFFE4D2), AppColors.background],
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                    AppSpacing.md,
                  ),
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const ClayIllustration(
                          asset: AppAssets.mascot,
                          height: 40,
                        ),
                        const SizedBox(width: AppSpacing.sm + 2),
                        Text(
                          AppConstants.appName,
                          style: AppTextStyles.h2.copyWith(
                            color: AppColors.brown,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: Transform.translate(
                        offset: const Offset(19, 0),
                        child: const ClayIllustration(
                          asset: AppAssets.mascot,
                          height: 148,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppConstants.tagline,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(
                        color: AppColors.brown,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Temukan warung terdekat, cek harga, dan pesan makan '
                      'tanpa ribet. Dibuat buat anak kos dan mahasiswa.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.brownSoft,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _BenefitRow(
                      icon: Icons.near_me_rounded,
                      title: 'Sekitar kamu',
                      description: 'Jarak dihitung dari posisi asli',
                      tint: AppColors.mintSoft,
                      iconColor: AppColors.mintDeep,
                    ),
                    const _BenefitRow(
                      icon: Icons.savings_rounded,
                      title: 'Mode Tanggal Tua',
                      description: 'Cari yang murah tanpa kehilangan rasa',
                      tint: AppColors.butterSoft,
                      iconColor: AppColors.brown,
                    ),
                    const _BenefitRow(
                      icon: Icons.receipt_long_rounded,
                      title: 'Pesan & riwayat',
                      description: 'Perlu akun — supaya pesanan tersimpan',
                      tint: AppColors.peachSoft,
                      iconColor: AppColors.primaryDark,
                    ),
                  ],
                ),
              ),
              // CTA dipin di bawah agar selalu terlihat tanpa scroll.
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  AppSpacing.md,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  border: Border(
                    top: BorderSide(color: AppColors.hairline, width: 1),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ClayButton(
                      label: 'Masuk',
                      icon: Icons.login_rounded,
                      isLoading: auth.isLoading,
                      onPressed: auth.isLoading
                          ? null
                          : () => _openAuth(context, signUp: false),
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    ClayButton(
                      label: 'Buat akun baru',
                      icon: Icons.person_add_alt_1_rounded,
                      variant: ClayButtonVariant.secondary,
                      onPressed: auth.isLoading
                          ? null
                          : () => _openAuth(context, signUp: true),
                    ),
                    if (AppConfig.allowGuestBrowsing) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs + 2),
                      ClayButton(
                        label: 'Lanjut sebagai tamu',
                        variant: ClayButtonVariant.ghost,
                        size: ClayButtonSize.medium,
                        onPressed: auth.isLoading
                            ? null
                            : () => _continueAsGuest(context),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Tamu bisa lihat warung & simpan favorit. Untuk memesan, '
                      'kamu perlu masuk atau daftar. Akun masih tersimpan di '
                      'perangkat (belum ada server).',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.micro.copyWith(
                        color: AppColors.muted,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.tint,
    required this.iconColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color tint;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: ClayCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        radius: AppRadius.md,
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: Clay.decoration(
                color: tint,
                radius: AppRadius.sm,
                depth: ClayDepth.soft,
              ),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTextStyles.bodyStrong),
                  Text(
                    description,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.brownSoft,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
