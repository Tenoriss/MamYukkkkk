import 'package:geolocator/geolocator.dart';

import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/location_result.dart';
import 'package:mamyukk/services/location_service.dart';
import 'package:mamyukk/services/storage_service.dart';

/// State lokasi pengguna: izin, koordinat aktif, dan fallback demo.
class LocationProvider extends ChangeNotifier {
  LocationProvider({
    LocationService service = const LocationService(),
    StorageService? storage,
  }) : _service = service,
       _storage = storage;

  final LocationService _service;
  final StorageService? _storage;

  LocationResult _result = const LocationResult.idle();
  bool _isBusy = false;

  LocationStatus get status => _result.status;
  Coordinate? get coordinate => _result.coordinate;
  double? get accuracyMeters => _result.accuracyMeters;
  String? get message => _result.message;

  /// True jika memakai koordinat demo/simpanan (bukan GPS aktif).
  bool get isFallback => _result.isFallback;

  bool get isBusy => _isBusy;
  bool get hasCoordinate => _result.hasCoordinate;
  bool get isGranted => _result.isGranted;
  bool get needsAppSettings => _result.needsAppSettings;
  bool get needsLocationSettings => _result.needsLocationSettings;

  String get areaLabel =>
      hasCoordinate ? AppDefaults.areaLabel : 'Lokasi belum aktif';

  String get coordinateLabel {
    final Coordinate? current = coordinate;
    if (current == null) return 'Lokasi belum aktif';
    return '${Formatters.decimal(current.latitude, digits: 4)}, '
        '${Formatters.decimal(current.longitude, digits: 4)}';
  }

  /// Versi ringkas [statusLabel] untuk baris sempit (header Home, Profil).
  String get compactStatusLabel {
    if (isFallback && hasCoordinate) return 'Mode demo';
    if (isGranted) return 'GPS aktif';
    return statusLabel;
  }

  /// Koordinat ringkas (3 desimal ≈ akurasi 110 m) untuk baris sempit.
  String get coordinateShortLabel {
    final Coordinate? current = coordinate;
    if (current == null) return 'Lokasi belum aktif';
    return '${Formatters.decimal(current.latitude, digits: 3)}, '
        '${Formatters.decimal(current.longitude, digits: 3)}';
  }

  /// Teks status untuk halaman izin lokasi & profil.
  String get statusLabel {
    switch (status) {
      case LocationStatus.idle:
        return 'Lokasi belum diaktifkan';
      case LocationStatus.requesting:
        return 'Mencari lokasi kamu…';
      case LocationStatus.granted:
        return isFallback ? 'Mode lokasi demo (Purwokerto)' : 'Lokasi aktif';
      case LocationStatus.denied:
        return 'Izin lokasi ditolak';
      case LocationStatus.deniedForever:
        return 'Izin lokasi ditolak permanen';
      case LocationStatus.serviceDisabled:
        return 'GPS perangkat nonaktif';
      case LocationStatus.unavailable:
        return 'Lokasi tidak tersedia';
    }
  }

  /// Dipanggil sekali saat aplikasi start.
  ///
  /// 1. Pulihkan koordinat terakhir dari storage (agar daftar langsung terisi).
  /// 2. Jika izin sudah pernah diberikan, ambil posisi terbaru secara senyap.
  Future<void> initialize() async {
    final Coordinate? saved = await _storage?.savedOrigin();
    if (saved != null) {
      _result = LocationResult(
        status: LocationStatus.granted,
        coordinate: saved,
        isFallback: true,
        message: 'Lokasi terakhir dari penyimpanan lokal.',
      );
      notifyListeners();
    }
    final LocationPermission permission = await _service.checkPermission();
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      await requestLocation(silent: true);
    }
  }

  /// Meminta izin & membaca posisi. Mengembalikan `true` bila berhasil.
  Future<bool> requestLocation({bool silent = false}) async {
    if (_isBusy) return hasCoordinate;
    _isBusy = true;
    if (!silent) {
      _result = LocationResult(
        status: LocationStatus.requesting,
        coordinate: _result.coordinate,
      );
      notifyListeners();
    }

    final LocationResult result = await _service.resolveCurrentLocation();
    _result = result;
    _isBusy = false;
    notifyListeners();

    if (result.hasCoordinate) {
      await _storage?.saveOrigin(result.coordinate);
    }
    return result.hasCoordinate;
  }

  /// Fallback untuk demo/perangkat tanpa GPS: pakai pusat Purwokerto.
  Future<void> useDemoLocation() async {
    _result = const LocationResult(
      status: LocationStatus.granted,
      coordinate: AppDefaults.coordinate,
      isFallback: true,
      message: 'Mode demo: memakai titik pusat Purwokerto.',
    );
    notifyListeners();
    await _storage?.saveOrigin(AppDefaults.coordinate);
  }

  /// Menyetel koordinat manual (mis. dari peta / pengaturan).
  Future<void> setCoordinate(Coordinate coordinate) async {
    _result = LocationResult(
      status: LocationStatus.granted,
      coordinate: coordinate,
      isFallback: true,
      message: 'Lokasi diatur manual.',
    );
    notifyListeners();
    await _storage?.saveOrigin(coordinate);
  }

  Future<bool> openAppSettings() => _service.openAppSettings();

  Future<bool> openLocationSettings() => _service.openLocationSettings();
}
