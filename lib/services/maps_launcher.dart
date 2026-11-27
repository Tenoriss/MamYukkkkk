import 'package:mamyukk/models/warung.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hasil percobaan membuka aplikasi peta eksternal.
enum MapsLaunchResult { opened, failed }

/// Membuka Google Maps (aplikasi/browser) untuk sebuah warung.
///
/// Dipisah dari widget supaya bisa dipakai di detail warung, kartu lokasi,
/// maupun kartu peta tanpa menduplikasi URL builder.
abstract final class MapsLauncher {
  /// URL petunjuk arah menuju warung.
  static Uri directionsUri(Warung warung) => Uri.parse(
    'https://www.google.com/maps/dir/?api=1'
    '&destination=${warung.latitude},${warung.longitude}'
    '&travelmode=driving',
  );

  /// URL pin lokasi warung (dipakai tombol "Buka di Google Maps").
  static Uri pinUri(Warung warung) => Uri.parse(
    'https://www.google.com/maps/search/?api=1'
    '&query=${Uri.encodeComponent(warung.name)}'
    '&query_place_id=${warung.latitude},${warung.longitude}'
    '&center=${warung.latitude},${warung.longitude}',
  );

  /// Membuka petunjuk arah. Mengembalikan status agar UI bisa memberi pesan.
  static Future<MapsLaunchResult> openDirections(Warung warung) =>
      _launch(directionsUri(warung));

  /// Membuka pin lokasi warung.
  static Future<MapsLaunchResult> openPin(Warung warung) =>
      _launch(pinUri(warung));

  static Future<MapsLaunchResult> _launch(Uri uri) async {
    try {
      final bool ok = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      return ok ? MapsLaunchResult.opened : MapsLaunchResult.failed;
    } catch (_) {
      return MapsLaunchResult.failed;
    }
  }
}
