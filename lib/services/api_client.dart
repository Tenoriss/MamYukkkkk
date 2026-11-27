import 'package:mamyukk/core/config/app_config.dart';

/// Kerangka klien REST API untuk **Fase 2** (PHP native + MySQL).
///
/// Pada Fase 1 kelas ini TIDAK dipanggil sama sekali: aplikasi berjalan penuh
/// dengan `MockWarungRepository`. Dependency `http` sengaja belum ditambahkan
/// agar tidak ada package yang tidak terpakai.
///
/// Langkah integrasi Fase 2:
/// 1. `flutter pub add http`
/// 2. Implementasi method di bawah memakai `package:http`.
/// 3. Buat `ApiWarungRepository implements WarungRepository` lalu daftarkan di
///    `WarungProvider` (lihat `AppConfig.useMockData`).
class ApiClient {
  const ApiClient({this.baseUrl = AppConfig.apiBaseUrl});

  final String baseUrl;

  /// Membentuk URL endpoint, mis. `warungs?category=bakso`.
  Uri endpoint(String path, [Map<String, String>? query]) {
    final Uri base = Uri.parse(baseUrl);
    final String normalized = path.startsWith('/') ? path.substring(1) : path;
    final String basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return base.replace(
      path: '$basePath/$normalized',
      queryParameters: query == null || query.isEmpty ? null : query,
    );
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
  }) {
    throw UnimplementedError(
      'Fase 2: GET ${endpoint(path, query)} belum diimplementasikan.',
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) {
    throw UnimplementedError(
      'Fase 2: POST ${endpoint(path)} belum diimplementasikan.',
    );
  }
}
