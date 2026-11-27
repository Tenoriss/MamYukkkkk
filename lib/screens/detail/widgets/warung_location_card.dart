import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mamyukk/core/config/app_config.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/pressable.dart';

/// Blok "Lokasi pada peta" di halaman detail warung.
///
/// - Jika API key tersedia → mini Google Map (lite mode) dengan marker clay.
/// - Jika belum → kartu koordinat + disclaimer, tanpa peta tiruan.
class WarungLocationCard extends StatelessWidget {
  const WarungLocationCard({
    required this.warung,
    required this.onOpenExternal,
    required this.onShowOnMap,
    super.key,
  });

  final Warung warung;

  /// Buka aplikasi peta eksternal (Google Maps).
  final VoidCallback onOpenExternal;

  /// Pindah ke tab Peta dengan warung terpilih.
  final VoidCallback onShowOnMap;

  static bool get hasMap => AppConfig.hasGoogleMapsApiKey && !kIsWeb;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClayCard(
          padding: EdgeInsets.zero,
          radius: AppRadius.lg,
          clipBehavior: Clip.antiAlias,
          child: hasMap ? _buildMap() : _buildCoordinates(),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        Row(
          children: <Widget>[
            Expanded(
              child: _ActionPill(
                icon: Icons.map_rounded,
                label: 'Lihat di peta',
                onTap: onShowOnMap,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _ActionPill(
                icon: Icons.open_in_new_rounded,
                label: 'Google Maps',
                onTap: onOpenExternal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMap() {
    final LatLng target = LatLng(warung.latitude, warung.longitude);
    return SizedBox(
      height: 148,
      width: double.infinity,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: target, zoom: 16),
        liteModeEnabled: true,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: false,
        myLocationButtonEnabled: false,
        markers: <Marker>{
          Marker(
            markerId: MarkerId('detail-${warung.id}'),
            position: target,
            infoWindow: InfoWindow(title: warung.name),
          ),
        },
      ),
    );
  }

  Widget _buildCoordinates() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.peachSoft, AppColors.butterSoft],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.place_rounded,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Koordinat warung', style: AppTextStyles.label),
                    Text(
                      '${warung.latitude.toStringAsFixed(5)}, '
                      '${warung.longitude.toStringAsFixed(5)}',
                      style: AppTextStyles.bodyStrong.copyWith(
                        fontSize: 13,
                        color: AppColors.brown,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Text(
            'Peta interaktif butuh GOOGLE_MAPS_API_KEY. Tanpa key, Mamyukk '
            'menampilkan koordinat apa adanya — bukan peta tiruan.',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.brownSoft,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      scale: 0.96,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: AppColors.primaryDark),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.captionStrong.copyWith(
                  color: AppColors.brown,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
