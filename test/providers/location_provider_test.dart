import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/location_result.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/services/location_service.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// LocationService palsu agar alur izin bisa diuji tanpa plugin GPS.
class _FakeLocationService extends LocationService {
  const _FakeLocationService(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> resolveCurrentLocation({
    bool requestPermission = true,
  }) async => result;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.denied;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('lokasi berhasil → status granted & koordinat tersimpan', () async {
    const _FakeLocationService service = _FakeLocationService(
      LocationResult(
        status: LocationStatus.granted,
        coordinate: Coordinate(latitude: -7.4249, longitude: 109.2396),
        accuracyMeters: 12,
      ),
    );
    final LocationProvider provider = LocationProvider(
      service: service,
      storage: StorageService(),
    );

    expect(provider.hasCoordinate, isFalse);
    final bool ok = await provider.requestLocation();
    expect(ok, isTrue);
    expect(provider.status, LocationStatus.granted);
    expect(provider.coordinateLabel, '-7,4249, 109,2396');
    expect(provider.accuracyMeters, 12);

    final Coordinate? saved = await StorageService().savedOrigin();
    expect(saved?.latitude, -7.4249);
  });

  test('izin ditolak → status denied dan pesan tersedia', () async {
    const _FakeLocationService service = _FakeLocationService(
      LocationResult(
        status: LocationStatus.denied,
        message: 'Izin lokasi belum diberikan.',
      ),
    );
    final LocationProvider provider = LocationProvider(
      service: service,
      storage: StorageService(),
    );

    final bool ok = await provider.requestLocation();
    expect(ok, isFalse);
    expect(provider.status, LocationStatus.denied);
    expect(provider.message, contains('belum diberikan'));
    expect(provider.hasCoordinate, isFalse);
  });

  test('izin ditolak permanen → needsAppSettings', () async {
    const _FakeLocationService service = _FakeLocationService(
      LocationResult(status: LocationStatus.deniedForever),
    );
    final LocationProvider provider = LocationProvider(
      service: service,
      storage: StorageService(),
    );

    await provider.requestLocation();
    expect(provider.needsAppSettings, isTrue);
    expect(provider.statusLabel, 'Izin lokasi ditolak permanen');
  });

  test('GPS nonaktif → needsLocationSettings', () async {
    const _FakeLocationService service = _FakeLocationService(
      LocationResult(status: LocationStatus.serviceDisabled),
    );
    final LocationProvider provider = LocationProvider(
      service: service,
      storage: StorageService(),
    );

    await provider.requestLocation();
    expect(provider.needsLocationSettings, isTrue);
  });

  test('lokasi demo memakai pusat Purwokerto dan ditandai fallback', () async {
    const _FakeLocationService service = _FakeLocationService(
      LocationResult.idle(),
    );
    final LocationProvider provider = LocationProvider(
      service: service,
      storage: StorageService(),
    );

    await provider.useDemoLocation();
    expect(provider.hasCoordinate, isTrue);
    expect(provider.isFallback, isTrue);
    expect(provider.coordinate, AppDefaults.coordinate);
    expect(provider.statusLabel, contains('demo'));
  });

  test('setCoordinate manual menyimpan koordinat', () async {
    const _FakeLocationService service = _FakeLocationService(
      LocationResult.idle(),
    );
    final LocationProvider provider = LocationProvider(
      service: service,
      storage: StorageService(),
    );

    await provider.setCoordinate(
      const Coordinate(latitude: -7.43, longitude: 109.24),
    );
    expect(provider.coordinate?.latitude, -7.43);
    final Coordinate? saved = await StorageService().savedOrigin();
    expect(saved?.longitude, 109.24);
  });
}
