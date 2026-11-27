import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/app_snackbar.dart';
import 'package:mamyukk/models/location_result.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:mamyukk/widgets/info_note.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Layar penjelasan & permintaan izin lokasi.
///
/// Tombol utama diletakkan pada bottom bar agar selalu terlihat di layar kecil.
class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  void _continue(BuildContext context) {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.shell, (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final LocationProvider location = context.watch<LocationProvider>();
    final bool granted = location.hasCoordinate;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ScreenBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenX,
              AppSpacing.lg,
              AppSpacing.screenX,
              AppSpacing.lg,
            ),
            children: <Widget>[
              Align(
                alignment: Alignment.center,
                child: ClayIllustration(
                  asset: 'assets/images/onboarding_nearby.png',
                  height: 168,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Biar Mamyukk tahu\nwarung di dekatmu',
                textAlign: TextAlign.center,
                style: AppTextStyles.h1,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Izin lokasi dipakai untuk menghitung jarak warung, mengurutkan '
                'yang paling dekat, dan menampilkan titik kamu di peta.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(color: AppColors.brownSoft),
              ),
              const SizedBox(height: AppSpacing.lg),
              const _Benefit(
                icon: Icons.near_me_rounded,
                title: 'Jarak akurat',
                description:
                    'Perhitungan Haversine dari posisi kamu ke warung.',
              ),
              const _Benefit(
                icon: Icons.lock_outline_rounded,
                title: 'Tidak disimpan di server',
                description:
                    'Koordinat hanya dipakai di perangkat pada Fase 1.',
              ),
              const _Benefit(
                icon: Icons.tune_rounded,
                title: 'Bisa diganti manual',
                description:
                    'Gunakan lokasi demo Purwokerto kapan pun kamu mau.',
              ),
              const SizedBox(height: AppSpacing.sm),
              _StatusCard(location: location),
              const SizedBox(height: AppSpacing.md),
              const InfoNote(
                text:
                    'Data warung pada Fase 1 adalah contoh untuk pengembangan dan belum terverifikasi.',
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenX,
          AppSpacing.md,
          AppSpacing.screenX,
          AppSpacing.md,
        ),
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.hairline)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ClayButton(
                label: granted ? 'Lanjut ke Home' : 'Aktifkan lokasi',
                icon: granted
                    ? Icons.arrow_forward_rounded
                    : Icons.my_location_rounded,
                isLoading: location.isBusy,
                onPressed: location.isBusy
                    ? null
                    : () async {
                        if (granted) {
                          _continue(context);
                          return;
                        }
                        final bool ok = await context
                            .read<LocationProvider>()
                            .requestLocation();
                        if (!context.mounted) return;
                        if (ok) {
                          showAppSnackBar(
                            context,
                            'Lokasi aktif. Selamat menjelajah!',
                            type: AppSnackType.success,
                          );
                          _continue(context);
                        } else {
                          showAppSnackBar(
                            context,
                            location.message ?? 'Izin lokasi belum diberikan.',
                            type: AppSnackType.warning,
                          );
                        }
                      },
              ),
              if (location.needsAppSettings || location.needsLocationSettings)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: ClayButton(
                    label: location.needsAppSettings
                        ? 'Buka pengaturan aplikasi'
                        : 'Aktifkan GPS perangkat',
                    icon: Icons.settings_rounded,
                    variant: ClayButtonVariant.secondary,
                    size: ClayButtonSize.medium,
                    onPressed: () async {
                      if (location.needsAppSettings) {
                        await location.openAppSettings();
                      } else {
                        await location.openLocationSettings();
                      }
                    },
                  ),
                ),
              if (location.status == LocationStatus.denied)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: ClayButton(
                    label: 'Coba lagi',
                    icon: Icons.refresh_rounded,
                    variant: ClayButtonVariant.secondary,
                    size: ClayButtonSize.medium,
                    onPressed: () => location.requestLocation(),
                  ),
                ),
              TextButton(
                onPressed: () {
                  context.read<LocationProvider>().useDemoLocation();
                  showAppSnackBar(
                    context,
                    'Mode demo aktif: titik pusat Purwokerto.',
                    type: AppSnackType.info,
                  );
                  _continue(context);
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                child: Text(
                  'Lanjut dengan lokasi demo',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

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
              decoration: BoxDecoration(
                color: AppColors.mintSoft,
                borderRadius: BorderRadius.circular(AppRadius.xs + 2),
              ),
              child: Icon(icon, size: 19, color: AppColors.mintDeep),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: AppTextStyles.bodyStrong),
                  Text(description, style: AppTextStyles.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.location});

  final LocationProvider location;

  @override
  Widget build(BuildContext context) {
    final bool isProblem =
        location.status == LocationStatus.denied ||
        location.status == LocationStatus.deniedForever ||
        location.status == LocationStatus.serviceDisabled ||
        location.status == LocationStatus.unavailable;

    final bool isIdle = location.status == LocationStatus.idle;
    final Color background = isProblem
        ? const Color(0xFFFFEFE9)
        : isIdle
        ? AppColors.butterSoft
        : AppColors.mintSoft;
    final Color foreground = isProblem
        ? AppColors.danger
        : isIdle
        ? AppColors.brown
        : AppColors.mintDeep;
    final IconData icon = isProblem
        ? Icons.warning_amber_rounded
        : isIdle
        ? Icons.info_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  location.statusLabel,
                  style: AppTextStyles.bodyStrong.copyWith(color: foreground),
                ),
                const SizedBox(height: 2),
                Text(
                  location.message ??
                      'Tekan "Aktifkan lokasi" lalu pilih "Izinkan saat aplikasi digunakan".',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.brownSoft,
                  ),
                ),
                if (location.accuracyMeters != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Akurasi ±${location.accuracyMeters!.round()} m · ${location.coordinateLabel}',
                      style: AppTextStyles.caption,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
