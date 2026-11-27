import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/coordinate.dart';

/// Status alur izin & pembacaan lokasi.
enum LocationStatus {
  idle,
  requesting,
  granted,
  denied,
  deniedForever,
  serviceDisabled,
  unavailable,
}

/// Hasil satu kali percobaan mendapatkan lokasi perangkat.
@immutable
class LocationResult {
  const LocationResult({
    required this.status,
    this.coordinate,
    this.accuracyMeters,
    this.message,
    this.isFallback = false,
  });

  const LocationResult.idle() : this(status: LocationStatus.idle);

  final LocationStatus status;
  final Coordinate? coordinate;
  final double? accuracyMeters;
  final String? message;

  /// True jika koordinat berasal dari lokasi demo/simpanan, bukan GPS aktif.
  final bool isFallback;

  bool get hasCoordinate => coordinate != null;

  bool get isGranted => status == LocationStatus.granted && coordinate != null;

  /// Perlu membuka pengaturan sistem untuk memberi izin.
  bool get needsAppSettings => status == LocationStatus.deniedForever;

  /// GPS perangkat mati.
  bool get needsLocationSettings => status == LocationStatus.serviceDisabled;

  @override
  String toString() =>
      'LocationResult($status, $coordinate, fallback: $isFallback)';
}
