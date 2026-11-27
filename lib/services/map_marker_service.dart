import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';

/// Kumpulan ikon marker clay (dimuat sekali, lalu dipakai ulang).
class MapMarkerIcons {
  const MapMarkerIcons({
    required this.warung,
    required this.warungActive,
    required this.user,
  });

  final BitmapDescriptor warung;
  final BitmapDescriptor warungActive;
  final BitmapDescriptor user;

  /// Ikon cadangan (tanpa aset) — dipakai unit test & fallback.
  static final MapMarkerIcons fallback = MapMarkerIcons(
    warung: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
    warungActive: BitmapDescriptor.defaultMarkerWithHue(
      BitmapDescriptor.hueRed,
    ),
    user: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
  );

  /// Memuat ikon PNG clay dari `assets/images/`.
  static Future<MapMarkerIcons> load() async {
    const ImageConfiguration config = ImageConfiguration(devicePixelRatio: 2.6);
    try {
      return MapMarkerIcons(
        warung: await BitmapDescriptor.asset(
          config,
          'assets/images/marker_warung.png',
        ),
        warungActive: await BitmapDescriptor.asset(
          config,
          'assets/images/marker_warung_active.png',
        ),
        user: await BitmapDescriptor.asset(
          config,
          'assets/images/marker_user.png',
        ),
      );
    } catch (_) {
      return fallback;
    }
  }
}

/// Membangun [Marker] peta dari daftar warung.
///
/// Logika dipisah dari widget agar bisa diuji tanpa plugin platform:
/// cukup kirim daftar warung + ikon, lalu periksa hasilnya.
abstract final class MapMarkerService {
  static const String userMarkerId = 'mamyukk-user';

  /// Anchor pin: ujung bawah pin menunjuk koordinat.
  static const Offset _pinAnchor = Offset(0.5, 0.97);

  static Set<Marker> build({
    required List<Warung> warungs,
    required MapMarkerIcons icons,
    Coordinate? origin,
    String? selectedId,
    ValueChanged<String>? onWarungTap,
  }) {
    return <Marker>{
      if (origin != null)
        Marker(
          markerId: const MarkerId(userMarkerId),
          position: LatLng(origin.latitude, origin.longitude),
          icon: icons.user,
          anchor: const Offset(0.5, 0.5),
          zIndexInt: 3,
          infoWindow: const InfoWindow(title: 'Lokasi kamu'),
        ),
      for (final Warung warung in warungs)
        Marker(
          markerId: MarkerId(warung.id),
          position: LatLng(warung.latitude, warung.longitude),
          icon: warung.id == selectedId ? icons.warungActive : icons.warung,
          anchor: _pinAnchor,
          zIndexInt: warung.id == selectedId ? 2 : 1,
          infoWindow: InfoWindow(
            title: warung.name,
            snippet: '${warung.priceLabel} · ${warung.distanceLabel}',
          ),
          onTap: onWarungTap == null ? null : () => onWarungTap(warung.id),
        ),
    };
  }
}
