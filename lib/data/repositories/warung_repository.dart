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

/// Implementasi repository terhubung ke backend PHP (`backend/tampil_data.php`)
/// di XAMPP lokal atau Hosting Hokas (1 database `db_mamyukk_kuliner`,
/// 1 tabel = 3 kolom: `id_warung`, `nama_warung`, `detail_kuliner`).
class ApiWarungRepository implements WarungRepository {
  ApiWarungRepository({ApiClient? client})
    : _client = client ?? const ApiClient();

  final ApiClient _client;

  @override
  Future<List<Warung>> fetchWarungs() async {
    final Map<String, dynamic> payload = await _client.getJson(
      'tampil_data.php',
      query: const <String, String>{'format': 'json'},
    );
    final List<dynamic> list =
        payload['data'] as List<dynamic>? ?? const <dynamic>[];
    return list
        .whereType<Map<String, dynamic>>()
        .map(fromThreeColumnOrFullJson)
        .toList(growable: false);
  }

  @override
  Future<Warung> addWarung(Warung warung) async {
    await _client.postJson('tambah_data.php', <String, dynamic>{
      'nama_warung': '${warung.name} (${warung.categoryLabel})',
      'detail_kuliner':
          '${warung.priceLabel} | Buka ${warung.hoursLabel} | ${warung.address}',
    });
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
