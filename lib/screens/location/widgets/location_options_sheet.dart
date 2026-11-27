import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/app_snackbar.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:provider/provider.dart';

/// Bottom sheet pengaturan lokasi (dipakai Home, Profil, dan layar izin).
Future<void> showLocationOptionsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.scrim,
    builder: (BuildContext sheetContext) => const _LocationOptionsSheet(),
  );
}

class _LocationOptionsSheet extends StatelessWidget {
  const _LocationOptionsSheet();

  @override
  Widget build(BuildContext context) {
    final LocationProvider location = context.watch<LocationProvider>();
    final bool busy = location.isBusy;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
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
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.peachSoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      Icons.my_location_rounded,
                      color: AppColors.primaryDark,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Lokasi kamu', style: AppTextStyles.h3),
                        Text(
                          location.statusLabel,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ClayCard(
                color: AppColors.white,
                inset: true,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.place_rounded,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        location.hasCoordinate
                            ? location.coordinateLabel
                            : 'Lokasi belum aktif',
                        style: AppTextStyles.bodyStrong,
                      ),
                    ),
                    if (location.accuracyMeters != null)
                      Text(
                        '±${location.accuracyMeters!.round()} m',
                        style: AppTextStyles.caption,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ClayButton(
                label: 'Gunakan lokasi saat ini',
                icon: Icons.gps_fixed_rounded,
                isLoading: busy,
                onPressed: busy
                    ? null
                    : () async {
                        final bool ok = await context
                            .read<LocationProvider>()
                            .requestLocation();
                        if (!context.mounted) return;
                        if (ok) {
                          Navigator.of(context).pop();
                          showAppSnackBar(
                            context,
                            'Lokasi berhasil diperbarui.',
                            type: AppSnackType.success,
                          );
                        } else {
                          showAppSnackBar(
                            context,
                            context.read<LocationProvider>().message ??
                                'Lokasi belum bisa dibaca.',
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
                        await context
                            .read<LocationProvider>()
                            .openAppSettings();
                      } else {
                        await context
                            .read<LocationProvider>()
                            .openLocationSettings();
                      }
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              ClayButton(
                label: 'Pakai lokasi demo (Purwokerto)',
                icon: Icons.science_rounded,
                variant: ClayButtonVariant.secondary,
                size: ClayButtonSize.medium,
                onPressed: () {
                  context.read<LocationProvider>().useDemoLocation();
                  Navigator.of(context).pop();
                  showAppSnackBar(
                    context,
                    'Mode demo aktif: titik pusat Purwokerto.',
                    type: AppSnackType.info,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Lokasi hanya dipakai untuk menghitung jarak warung di perangkatmu. '
                'Belum ada data yang dikirim ke server pada Fase 1.',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
