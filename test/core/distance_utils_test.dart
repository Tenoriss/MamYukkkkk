import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/utils/distance_utils.dart';

void main() {
  group('GeoUtils.haversineKm', () {
    test('jarak titik yang sama adalah 0', () {
      expect(
        GeoUtils.haversineKm(
          fromLat: -7.4249,
          fromLng: 109.2396,
          toLat: -7.4249,
          toLng: 109.2396,
        ),
        0,
      );
    });

    test('Purwokerto ke Yogyakarta sekitar 130-160 km', () {
      final double km = GeoUtils.haversineKm(
        fromLat: -7.4249,
        fromLng: 109.2396,
        toLat: -7.7956,
        toLng: 110.3695,
      );
      expect(km, greaterThan(120));
      expect(km, lessThan(180));
    });

    test('selisih 0.01 derajat lintang ~ 1.11 km', () {
      final double km = GeoUtils.haversineKm(
        fromLat: -7.4249,
        fromLng: 109.2396,
        toLat: -7.4349,
        toLng: 109.2396,
      );
      expect(km, closeTo(1.11, 0.05));
    });

    test('simetris (A ke B = B ke A)', () {
      final double ab = GeoUtils.haversineKm(
        fromLat: -7.42,
        fromLng: 109.23,
        toLat: -7.44,
        toLng: 109.25,
      );
      final double ba = GeoUtils.haversineKm(
        fromLat: -7.44,
        fromLng: 109.25,
        toLat: -7.42,
        toLng: 109.23,
      );
      expect(ab, closeTo(ba, 0.0001));
    });
  });

  group('GeoUtils.isValidCoordinate', () {
    test('menolak 0,0 dan di luar rentang', () {
      expect(GeoUtils.isValidCoordinate(0, 0), isFalse);
      expect(GeoUtils.isValidCoordinate(-91, 10), isFalse);
      expect(GeoUtils.isValidCoordinate(10, 181), isFalse);
      expect(GeoUtils.isValidCoordinate(-7.4249, 109.2396), isTrue);
    });
  });

  group('GeoUtils.isWithinRadiusKm', () {
    test('titik dekat masuk radius, titik jauh tidak', () {
      expect(
        GeoUtils.isWithinRadiusKm(
          fromLat: -7.4249,
          fromLng: 109.2396,
          toLat: -7.4259,
          toLng: 109.2396,
          radiusKm: 1,
        ),
        isTrue,
      );
      expect(
        GeoUtils.isWithinRadiusKm(
          fromLat: -7.4249,
          fromLng: 109.2396,
          toLat: -7.5249,
          toLng: 109.2396,
          radiusKm: 1,
        ),
        isFalse,
      );
    });
  });
}
