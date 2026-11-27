import 'package:mamyukk/core/config/app_config.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/warung.dart';

/// Layanan integrasi Google Maps Places API untuk merekomendasikan tempat makan
/// yang sedang buka di sekitar koordinat GPS pengguna secara real-time.
///
/// Ketika `GOOGLE_MAPS_API_KEY` diisi (atau melewati proxy backend Fase 3),
/// layanan ini membentuk query Nearby Search berdasarkan:
/// - `location`: koordinat asli pengguna (`latitude,longitude`)
/// - `radius`: radius pencarian dalam meter (default 2500m)
/// - `type`: `restaurant`
/// - `opennow`: `true` (hanya tempat makan yang sedang buka pada jam akses)
class GooglePlacesService {
  const GooglePlacesService({this.apiKey = AppConfig.googleMapsApiKey});

  final String apiKey;

  bool get isConfigured => apiKey.trim().isNotEmpty;

  /// Membentuk URI Google Places Nearby Search untuk tempat makan yang buka.
  Uri buildNearbyOpenRestaurantsUri({
    required Coordinate origin,
    int radiusMeters = 2500,
    String? keyword,
    bool openNow = true,
  }) {
    final Map<String, String> params = <String, String>{
      'location': '${origin.latitude},${origin.longitude}',
      'radius': '$radiusMeters',
      'type': 'restaurant',
      'language': 'id',
      if (openNow) 'opennow': 'true',
      if (keyword != null && keyword.trim().isNotEmpty)
        'keyword': keyword.trim(),
      if (apiKey.trim().isNotEmpty) 'key': apiKey.trim(),
    };
    return Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/nearbysearch/json',
      params,
    );
  }

  /// Mengonversi satu item hasil JSON Google Places API menjadi model [Warung]
  /// lengkap dengan jarak Haversine dari posisi pengguna dan jam buka.
  Warung parsePlaceResult(
    Map<String, dynamic> place, {
    Coordinate? userOrigin,
    bool isNightBegadang = false,
  }) {
    final Map<String, dynamic>? geometry =
        place['geometry'] as Map<String, dynamic>?;
    final Map<String, dynamic>? loc =
        geometry?['location'] as Map<String, dynamic>?;
    final double lat =
        (loc?['lat'] as num?)?.toDouble() ?? AppDefaults.latitude;
    final double lng =
        (loc?['lng'] as num?)?.toDouble() ?? AppDefaults.longitude;

    final String name = place['name'] as String? ?? 'Warung Kuliner';
    final String address =
        (place['vicinity'] as String?) ??
        (place['formatted_address'] as String?) ??
        AppDefaults.city;
    final double rating = (place['rating'] as num?)?.toDouble() ?? 4.5;
    final int reviews = (place['user_ratings_total'] as num?)?.toInt() ?? 0;
    final int priceLevel = (place['price_level'] as num?)?.toInt() ?? 1;

    final Map<String, dynamic>? openingHours =
        place['opening_hours'] as Map<String, dynamic>?;
    final bool openNow = openingHours?['open_now'] as bool? ?? true;

    final int priceMin = switch (priceLevel) {
      0 => 6000,
      1 => 10000,
      2 => 15000,
      _ => 22000,
    };
    final int priceMax = priceMin + 8000;

    final String categoryId = _inferCategory(name);
    final String openTime = isNightBegadang ? '17:00' : '08:00';
    final String closeTime = isNightBegadang
        ? '02:00'
        : (openNow ? '23:00' : '20:00');

    final Coordinate coord = Coordinate(latitude: lat, longitude: lng);
    final double? distanceKm = userOrigin?.distanceToKm(coord);

    return Warung(
      id: (place['place_id'] as String?) ?? 'gplace-${name.hashCode}',
      name: name,
      address: address,
      latitude: lat,
      longitude: lng,
      categoryId: categoryId,
      priceMin: priceMin,
      priceMax: priceMax,
      description:
          'Direkomendasikan otomatis berdasarkan lokasi Google Maps di sekitarmu.',
      imageAsset: _defaultImageForCategory(categoryId),
      openTime: openTime,
      closeTime: closeTime,
      rating: rating,
      reviewCount: reviews,
      tags: <String>[
        if (openNow) 'Buka sekarang',
        if (isNightBegadang) 'Buka malam',
        'Google Maps',
      ],
      studentFriendly: priceLevel <= 1,
      distanceKm: distanceKm,
    );
  }

  String _inferCategory(String name) {
    final String lower = name.toLowerCase();
    if (lower.contains('bakso')) return FoodCategory.bakso.id;
    if (lower.contains('mie')) return FoodCategory.mieAyam.id;
    if (lower.contains('nasi goreng') || lower.contains('nasgor')) {
      return FoodCategory.nasiGoreng.id;
    }
    if (lower.contains('geprek') || lower.contains('ayam')) {
      return FoodCategory.ayamGeprek.id;
    }
    if (lower.contains('sate') || lower.contains('taichan')) {
      return FoodCategory.sate.id;
    }
    if (lower.contains('soto')) return FoodCategory.soto.id;
    if (lower.contains('kopi') ||
        lower.contains('es ') ||
        lower.contains('cafe')) {
      return FoodCategory.minuman.id;
    }
    return FoodCategory.rumahan.id;
  }

  String _defaultImageForCategory(String categoryId) {
    switch (categoryId) {
      case 'bakso':
        return AppAssets.foodBakso;
      case 'mie_ayam':
        return AppAssets.foodMieAyam;
      case 'nasi_goreng':
        return AppAssets.foodNasiGoreng;
      case 'ayam_geprek':
        return AppAssets.foodAyamGeprek;
      case 'sate':
        return AppAssets.foodSate;
      case 'soto':
        return AppAssets.foodSoto;
      default:
        return AppAssets.foodNasiGoreng;
    }
  }
}
