import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/location_result.dart';

/// Pembungkus Geolocator.
///
/// Semua interaksi dengan plugin GPS dikumpulkan di sini supaya:
/// - mudah dites / diganti (mis. fake location saat demo),
/// - UI tidak perlu tahu detail plugin.
class LocationService {
  const LocationService();

  /// Batas waktu pembacaan GPS (perangkat low-end bisa lambat).
  static const Duration timeLimit = Duration(seconds: 15);

  /// Cek izin tanpa memunculkan dialog.
  ///
  /// Dibungkus try/catch agar aman di lingkungan tanpa plugin (unit test/web).
  Future<LocationPermission> checkPermission() async {
    try {
      return await Geolocator.checkPermission();
    } catch (_) {
      return LocationPermission.denied;
    }
  }

  /// Alur lengkap: cek GPS aktif -> cek izin -> ambil posisi.
  ///
  /// [requestPermission] = false dipakai untuk pembacaan senyap saat startup.
  Future<LocationResult> resolveCurrentLocation({
    bool requestPermission = true,
  }) async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationStatus.serviceDisabled,
          message: 'Layanan lokasi (GPS) perangkat belum aktif.',
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          status: LocationStatus.deniedForever,
          message: 'Izin lokasi ditolak permanen. Aktifkan lewat Pengaturan.',
        );
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        return const LocationResult(
          status: LocationStatus.denied,
          message: 'Izin lokasi belum diberikan.',
        );
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: timeLimit,
        ),
      );

      return LocationResult(
        status: LocationStatus.granted,
        coordinate: Coordinate(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
        accuracyMeters: position.accuracy,
      );
    } on TimeoutException {
      return const LocationResult(
        status: LocationStatus.unavailable,
        message:
            'Gagal mendapatkan posisi (timeout). Coba lagi di area terbuka.',
      );
    } on LocationServiceDisabledException {
      return const LocationResult(
        status: LocationStatus.serviceDisabled,
        message: 'Layanan lokasi (GPS) perangkat belum aktif.',
      );
    } on PermissionDeniedException {
      return const LocationResult(
        status: LocationStatus.denied,
        message: 'Izin lokasi belum diberikan.',
      );
    } catch (error) {
      return LocationResult(
        status: LocationStatus.unavailable,
        message: 'Lokasi tidak dapat dibaca: $error',
      );
    }
  }

  /// Membuka halaman pengaturan aplikasi (untuk izin "jangan tanya lagi").
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  /// Membuka pengaturan lokasi perangkat.
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
