import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/models/location_result.dart';
import 'package:mamyukk/services/location_service.dart';

/// Uji alur Geolocator dengan MethodChannel tiruan.
///
/// Channel `flutter.baseflow.com/geolocator` adalah jembatan resmi plugin,
/// jadi kita bisa mensimulasikan semua kondisi izin/GPS tanpa perangkat.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel(
    'flutter.baseflow.com/geolocator',
  );
  const LocationService service = LocationService();

  /// Nilai permission Geolocator: 0 denied, 1 deniedForever, 2 whileInUse,
  /// 3 always.
  void mockGeolocator({
    required int permission,
    required bool serviceEnabled,
    int? permissionAfterRequest,
    bool positionFails = false,
  }) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
          switch (call.method) {
            case 'checkPermission':
              return permission;
            case 'requestPermission':
              return permissionAfterRequest ?? permission;
            case 'isLocationServiceEnabled':
              return serviceEnabled;
            case 'getCurrentPosition':
              if (positionFails) {
                throw PlatformException(
                  code: 'LOCATION_ERROR',
                  message: 'simulasi gagal baca posisi',
                );
              }
              return <String, dynamic>{
                'latitude': -7.4249,
                'longitude': 109.2396,
                'accuracy': 12.5,
                'altitude': 100.0,
                'heading': 0.0,
                'speed': 0.0,
                'speed_accuracy': 0.0,
                'timestamp': DateTime.now().millisecondsSinceEpoch,
                'isMocked': false,
              };
            default:
              return null;
          }
        });
  }

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('GPS aktif + izin diberikan → koordinat terbaca', () async {
    mockGeolocator(permission: 2, serviceEnabled: true);

    final LocationResult result = await service.resolveCurrentLocation();
    expect(result.status, LocationStatus.granted);
    expect(result.coordinate?.latitude, closeTo(-7.4249, 1e-9));
    expect(result.coordinate?.longitude, closeTo(109.2396, 1e-9));
    expect(result.accuracyMeters, closeTo(12.5, 1e-9));
    expect(result.hasCoordinate, isTrue);
  });

  test('GPS perangkat mati → serviceDisabled', () async {
    mockGeolocator(permission: 2, serviceEnabled: false);

    final LocationResult result = await service.resolveCurrentLocation();
    expect(result.status, LocationStatus.serviceDisabled);
    expect(result.needsLocationSettings, isTrue);
    expect(result.hasCoordinate, isFalse);
  });

  test('Izin ditolak lalu disetujui saat diminta → granted', () async {
    mockGeolocator(
      permission: 0,
      permissionAfterRequest: 2,
      serviceEnabled: true,
    );

    final LocationResult result = await service.resolveCurrentLocation();
    expect(result.status, LocationStatus.granted);
  });

  test('Izin ditolak & tidak diminta → denied tanpa koordinat', () async {
    mockGeolocator(permission: 0, serviceEnabled: true);

    final LocationResult result = await service.resolveCurrentLocation(
      requestPermission: false,
    );
    expect(result.status, LocationStatus.denied);
    expect(result.coordinate, isNull);
  });

  test('Izin ditolak permanen → deniedForever + butuh pengaturan', () async {
    mockGeolocator(permission: 1, serviceEnabled: true);

    final LocationResult result = await service.resolveCurrentLocation();
    expect(result.status, LocationStatus.deniedForever);
    expect(result.needsAppSettings, isTrue);
  });

  test('Gagal membaca posisi → unavailable dengan pesan', () async {
    mockGeolocator(permission: 2, serviceEnabled: true, positionFails: true);

    final LocationResult result = await service.resolveCurrentLocation();
    expect(result.status, LocationStatus.unavailable);
    expect(result.message, isNotNull);
  });
}
