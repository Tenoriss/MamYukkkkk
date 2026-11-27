import 'dart:math' as math;

/// Perhitungan jarak geografis (Haversine) tanpa dependency tambahan.
abstract final class GeoUtils {
  /// Radius rata-rata bumi dalam kilometer.
  static const double earthRadiusKm = 6371.0088;

  static double _toRadians(double degrees) => degrees * math.pi / 180;

  /// Jarak antara dua koordinat dalam kilometer.
  static double haversineKm({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    final double dLat = _toRadians(toLat - fromLat);
    final double dLng = _toRadians(toLng - fromLng);
    final double sinLat = math.sin(dLat / 2);
    final double sinLng = math.sin(dLng / 2);
    final double a =
        sinLat * sinLat +
        math.cos(_toRadians(fromLat)) *
            math.cos(_toRadians(toLat)) *
            sinLng *
            sinLng;
    final double c = 2 * math.asin(math.min(1, math.sqrt(a)));
    return earthRadiusKm * c;
  }

  /// Apakah koordinat valid (bukan 0,0 dan dalam rentang bumi).
  static bool isValidCoordinate(double latitude, double longitude) {
    if (latitude.abs() > 90 || longitude.abs() > 180) return false;
    if (latitude == 0 && longitude == 0) return false;
    return true;
  }

  /// Bounding box kasar untuk filter radius sebelum Haversine (optimasi).
  static bool isWithinRadiusKm({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
    required double radiusKm,
  }) {
    final double latDelta = (toLat - fromLat).abs();
    final double lngDelta = (toLng - fromLng).abs();
    // 1 derajat lintang ~ 111 km; gunakan pendekatan konservatif.
    if (latDelta > radiusKm / 111) return false;
    final double lngScale = 111 * math.cos(_toRadians(fromLat)).abs();
    if (lngScale > 1 && lngDelta > radiusKm / lngScale) return false;
    return haversineKm(
          fromLat: fromLat,
          fromLng: fromLng,
          toLat: toLat,
          toLng: toLng,
        ) <=
        radiusKm;
  }
}
