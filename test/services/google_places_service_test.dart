import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/services/google_places_service.dart';

void main() {
  group('GooglePlacesService', () {
    test('membentuk URI nearbysearch dengan koordinat & opennow=true', () {
      const GooglePlacesService service = GooglePlacesService(
        apiKey: 'AIzaTestKey123',
      );
      final Uri uri = service.buildNearbyOpenRestaurantsUri(
        origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
        radiusMeters: 2000,
      );

      expect(uri.host, 'maps.googleapis.com');
      expect(uri.path, '/maps/api/place/nearbysearch/json');
      expect(uri.queryParameters['location'], '-7.4249,109.2396');
      expect(uri.queryParameters['radius'], '2000');
      expect(uri.queryParameters['opennow'], 'true');
      expect(uri.queryParameters['key'], 'AIzaTestKey123');
    });

    test('parsePlaceResult mengonversi JSON Google Places menjadi Warung', () {
      const GooglePlacesService service = GooglePlacesService();
      final Warung warung = service.parsePlaceResult(
        <String, dynamic>{
          'place_id': 'ChIJ12345',
          'name': 'Nasi Goreng Begadang Kampus',
          'vicinity': 'Jl. HR Bunyamin, Purwokerto',
          'rating': 4.8,
          'user_ratings_total': 150,
          'price_level': 1,
          'opening_hours': <String, dynamic>{'open_now': true},
          'geometry': <String, dynamic>{
            'location': <String, dynamic>{'lat': -7.4200, 'lng': 109.2400},
          },
        },
        userOrigin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
        isNightBegadang: true,
      );

      expect(warung.id, 'ChIJ12345');
      expect(warung.name, 'Nasi Goreng Begadang Kampus');
      expect(warung.categoryId, 'nasi_goreng');
      expect(warung.isOpenForBegadang, isTrue);
      expect(warung.distanceKm, isNotNull);
    });
  });
}
