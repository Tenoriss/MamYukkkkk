/// Konfigurasi lingkungan aplikasi.
///
/// Nilai sensitif (API key) TIDAK ditulis di source code, melainkan dikirim
/// lewat `--dart-define` saat build/run:
///
/// ```
/// flutter run --dart-define=GOOGLE_MAPS_API_KEY=AIza...
/// ```
abstract final class AppConfig {
  const AppConfig._();

  /// API key Google Maps (kosong = peta belum aktif).
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );

  static bool get hasGoogleMapsApiKey => googleMapsApiKey.trim().isNotEmpty;

  /// Base URL REST API Fase 2 (PHP). Default `10.0.2.2` = localhost dari
  /// Android Emulator. Belum dipakai pada Fase 1.
  static const String apiBaseUrl = String.fromEnvironment(
    'MAMYUKK_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  /// Izinkan "Lanjut sebagai tamu" dari landing page.
  ///
  /// Set `false` bila ingin **wajib login** sebelum masuk aplikasi.
  static const bool allowGuestBrowsing = true;

  /// Fase 1 selalu memakai mock data. Ubah ke `false` saat Fase 2 dan daftarkan
  /// `ApiWarungRepository` di `WarungProvider`.
  static const bool useMockData = true;
}
