import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/services/api_client.dart';

/// Kontrak sumber data warung.
///
/// UI hanya bergantung pada interface ini, sehingga Fase 2 cukup membuat
/// implementasi `ApiWarungRepository` (PHP REST API) tanpa menyentuh UI.
abstract class WarungRepository {
  /// Mengambil seluruh warung.
  Future<List<Warung>> fetchWarungs();

  /// Menyimpan warung baru. Fase 1: hanya ke state lokal.
  Future<Warung> addWarung(Warung warung);
}

/// Implementasi mock (Fase 1) dengan latensi buatan agar state loading teruji.
class MockWarungRepository implements WarungRepository {
  MockWarungRepository({
    List<Warung>? seed,
    this.latency = const Duration(milliseconds: 240),
  }) : _items = List<Warung>.of(seed ?? MockWarungs.all);

  final List<Warung> _items;
  final Duration latency;

  @override
  Future<List<Warung>> fetchWarungs() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<Warung>.unmodifiable(_items);
  }

  @override
  Future<Warung> addWarung(Warung warung) async {
    _items.insert(0, warung);
    return warung;
  }
}

/// Implementasi repository terhubung ke Public API backend PHP
/// (`backend/api/warungs.php` & `backend/tampil_data.php`) di XAMPP lokal
/// atau Hosting Hokas (1 database `db_mamyukk_kuliner`, 1 tabel = 3 kolom:
/// `id_warung`, `nama_warung`, `detail_kuliner`).
///
/// Catatan Arsitektur Mamyukk Core:
/// - Aplikasi Flutter menggunakan pendekatan **Guest-First** dan hanya
///   mengonsumsi Public API (`GET`).
/// - Seluruh operasi tambah/edit/hapus warung di database dilakukan melalui
///   Website Admin Console terpisah yang memanggil Admin API terautentikasi
///   (`backend/api/admin/warungs.php`). Aplikasi mobile TIDAK pernah menyimpan
///   token Admin API.
class ApiWarungRepository implements WarungRepository {
  ApiWarungRepository({ApiClient? client})
    : _client = client ?? const ApiClient();

  final ApiClient _client;

  @override
  Future<List<Warung>> fetchWarungs() async {
    Map<String, dynamic> payload;
    try {
      payload = await _client.getJson('api/warungs.php');
    } catch (_) {
      payload = await _client.getJson(
        'tampil_data.php',
        query: const <String, String>{'format': 'json'},
      );
    }
    final List<dynamic> list =
        payload['data'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(fromThreeColumnOrFullJson)
        .toList(growable: false);
  }

  /// Mengambil detail satu warung berdasarkan `id_warung` dari Public API.
  Future<Warung> fetchWarungDetail(String id) async {
    final Map<String, dynamic> payload = await _client.getJson(
      'api/warung_detail.php',
      query: <String, String>{'id': id},
    );
    final Map<String, dynamic> data =
        payload['data'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return fromThreeColumnOrFullJson(data);
  }

  @override
  Future<Warung> addWarung(Warung warung) async {
    // Pada arsitektur Guest-First Mamyukk Core, mutasi database server
    // dikhususkan bagi Admin Console melalui Admin API terproteksi.
    // Penambahan dari aplikasi pengguna disimpan sebagai saran lokal di sesi.
    return warung;
  }

  /// Konversi fleksibel: mendukung baris 3 kolom (`id_warung`, `nama_warung`,
  /// `detail_kuliner`) maupun JSON lengkap `Warung.fromJson`.
  static Warung fromThreeColumnOrFullJson(Map<String, dynamic> json) {
    if (json.containsKey('name') && json.containsKey('price_min')) {
      return Warung.fromJson(json);
    }
    final String id = (json['id_warung'] ?? json['id'] ?? '1').toString();
    final String namaWarung =
        (json['nama_warung'] as String?) ?? 'Warung Mamyukk';
    final String detailKuliner = (json['detail_kuliner'] as String?) ?? '';
    final List<String> parts = detailKuliner
        .split('|')
        .map((String s) => s.trim())
        .toList();
    final String address = parts.length >= 3 ? parts[2] : AppDefaults.city;
    final bool isBegadang = detailKuliner.toLowerCase().contains('begadang');

    return Warung(
      id: 'db-$id',
      name: namaWarung,
      address: address,
      latitude: AppDefaults.latitude,
      longitude: AppDefaults.longitude,
      categoryId: 'bakso',
      priceMin: 10000,
      priceMax: 18000,
      description: detailKuliner,
      imageAsset: AppAssets.foodBakso,
      openTime: isBegadang ? '17:00' : '09:00',
      closeTime: isBegadang ? '02:00' : '21:00',
      rating: 4.7,
      reviewCount: 120,
      studentFriendly: true,
    );
  }
}
