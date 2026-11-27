import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mamyukk/core/config/app_config.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/map/widgets/map_setup_placeholder.dart';
import 'package:mamyukk/services/map_marker_service.dart';
import 'package:mamyukk/screens/map/widgets/warung_map_card.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/clay_icon_button.dart';
import 'package:mamyukk/widgets/screen_background.dart';
import 'package:provider/provider.dart';

/// Peta interaktif warung (google_maps_flutter).
///
/// Tanpa API key, layar ini menampilkan [MapSetupPlaceholder] — bukan peta
/// tiruan — agar konfigurasi yang kurang jelas terlihat.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  MapMarkerIcons _icons = MapMarkerIcons.fallback;

  /// Id terakhir yang kameranya sudah dianimasikan (mencegah animasi berulang
  /// setiap rebuild).
  String? _animatedForId;

  static const double _defaultZoom = 14.4;
  static const double _focusZoom = 15.6;

  @override
  void initState() {
    super.initState();
    MapMarkerIcons.load().then((MapMarkerIcons icons) {
      if (!mounted) return;
      setState(() => _icons = icons);
    });
  }

  void _recenter() {
    final LocationProvider location = context.read<LocationProvider>();
    final Coordinate coordinate = location.coordinate ?? AppDefaults.coordinate;
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(coordinate.latitude, coordinate.longitude),
        _focusZoom,
      ),
    );
  }

  /// Memilih warung: state disimpan di provider agar bisa dipicu dari
  /// halaman detail ("Lihat di peta").
  void _select(Warung warung) {
    context.read<WarungProvider>().focusOnMap(warung.id);
  }

  void _clearSelection() {
    context.read<WarungProvider>().clearMapFocus();
  }

  void _animateToWarung(Warung warung) {
    if (_animatedForId == warung.id) return;
    _animatedForId = warung.id;
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(warung.latitude, warung.longitude),
        _focusZoom,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final WarungProvider provider = context.watch<WarungProvider>();
    final LocationProvider location = context.watch<LocationProvider>();
    final List<Warung> warungs = provider.results;
    final String? selectedId = provider.mapFocusId;
    final Warung? selected = selectedId == null
        ? null
        : provider.byId(selectedId);
    final Coordinate origin = location.coordinate ?? AppDefaults.coordinate;

    final bool mapsAvailable = AppConfig.hasGoogleMapsApiKey && !kIsWeb;

    if (!mapsAvailable) {
      // Tanpa API key: interaksi "pilih titik → kartu info → detail" tetap ada,
      // hanya petanya yang jujur belum aktif (tanpa peta tiruan).
      return ScreenBackground(
        child: Stack(
          children: <Widget>[
            SafeArea(
              bottom: false,
              child: MapSetupPlaceholder(
                warungs: warungs,
                onSelect: _select,
                selectedId: selectedId,
              ),
            ),
            if (selected != null)
              Positioned(
                left: AppSpacing.lg,
                right: AppSpacing.lg,
                bottom: AppSpacing.bottomNavInset,
                child: WarungMapCard(
                  warung: selected,
                  onDismiss: _clearSelection,
                  onOpenDetail: () =>
                      AppNavigation.openWarungDetail(context, selected),
                ),
              ),
          ],
        ),
      );
    }

    if (selected != null) {
      // Kamera digeser setelah frame agar controller siap.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _animateToWarung(selected);
      });
    }

    final Set<Marker> markers = MapMarkerService.build(
      warungs: warungs,
      icons: _icons,
      origin: origin,
      selectedId: selectedId,
      onWarungTap: (String id) => provider.focusOnMap(id),
    );

    return ScreenBackground(
      showDecorations: false,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(origin.latitude, origin.longitude),
                zoom: _defaultZoom,
              ),
              markers: markers,
              myLocationEnabled: location.isGranted,
              myLocationButtonEnabled: false,
              compassEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
              },
              onTap: (_) => _clearSelection(),
              padding: EdgeInsets.only(
                top: 90,
                bottom: selected == null ? 0 : 210,
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  0,
                ),
                child: ClayCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + 2,
                  ),
                  radius: AppRadius.md,
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.map_rounded,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Peta warung', style: AppTextStyles.h3),
                            Text(
                              '${warungs.length} titik · ${location.hasCoordinate ? location.statusLabel : 'lokasi belum aktif'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      ClayIconButton(
                        icon: Icons.my_location_rounded,
                        size: 34,
                        background: AppColors.mint,
                        onTap: _recenter,
                        tooltip: 'Kembali ke lokasi saya',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: AppSpacing.lg,
            bottom: selected == null
                ? AppSpacing.bottomNavInset
                : AppSpacing.bottomNavInset + 178,
            child: ClayIconButton(
              icon: Icons.list_rounded,
              background: AppColors.butter,
              tooltip: 'Titik terdekat',
              onTap: warungs.isEmpty ? () {} : () => _select(warungs.first),
            ),
          ),
          if (selected != null)
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.bottomNavInset,
              child: WarungMapCard(
                warung: selected,
                onDismiss: _clearSelection,
                onOpenDetail: () =>
                    AppNavigation.openWarungDetail(context, selected),
              ),
            ),
        ],
      ),
    );
  }
}
