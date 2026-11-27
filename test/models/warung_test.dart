import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/price_range.dart';
import 'package:mamyukk/models/warung.dart';

void main() {
  group('MockWarungs', () {
    test('berisi minimal 10 warung contoh dengan field lengkap', () {
      expect(MockWarungs.all.length, greaterThanOrEqualTo(10));
      for (final Warung warung in MockWarungs.all) {
        expect(warung.id, isNotEmpty);
        expect(warung.name, isNotEmpty);
        expect(warung.address, isNotEmpty);
        expect(warung.description.length, greaterThan(20));
        expect(warung.imageAsset, startsWith('assets/'));
        expect(warung.priceMin, greaterThan(0));
        expect(warung.priceMax, greaterThanOrEqualTo(warung.priceMin));
        expect(warung.latitude, lessThan(0)); // Purwokerto = lintang selatan
        expect(warung.longitude, greaterThan(100));
        expect(warung.category, isNot(FoodCategory.all));
      }
    });

    test('id unik', () {
      final Set<String> ids = MockWarungs.all.map((Warung w) => w.id).toSet();
      expect(ids.length, MockWarungs.all.length);
    });
  });

  group('Warung', () {
    final Warung sample = MockWarungs.all.first;

    test('label harga & jam operasional', () {
      expect(sample.priceLabel, contains('Rp'));
      expect(sample.hoursLabel, contains('–'));
      expect(sample.openStatusLabel, anyOf('Buka sekarang', 'Tutup'));
    });

    test('distanceKm null sebelum dihitung', () {
      expect(sample.hasDistance, isFalse);
      final Warung withDistance = sample.withDistance(1.234);
      expect(withDistance.hasDistance, isTrue);
      expect(withDistance.distanceLabel, '1,2 km');
      // copyWith tanpa argumen distance tetap mempertahankan nilai lama
      expect(withDistance.copyWith(name: 'Baru').distanceLabel, '1,2 km');
    });

    test('json round-trip menjaga data inti', () {
      final Map<String, dynamic> json = sample.toJson();
      final Warung parsed = Warung.fromJson(json);
      expect(parsed.id, sample.id);
      expect(parsed.name, sample.name);
      expect(parsed.categoryId, sample.categoryId);
      expect(parsed.priceMin, sample.priceMin);
      expect(parsed.latitude, sample.latitude);
      expect(parsed.tags, sample.tags);
    });

    test('fromJson tahan terhadap payload minim', () {
      final Warung parsed = Warung.fromJson(<String, dynamic>{
        'id': 99,
        'name': 'Warung Uji',
      });
      expect(parsed.id, '99');
      expect(parsed.priceMin, 0);
      expect(parsed.tags, isEmpty);
    });

    test('coordinate & jarak Haversine', () {
      final Coordinate a = sample.coordinate;
      final Coordinate b = MockWarungs.all.last.coordinate;
      expect(a.distanceToKm(b), greaterThan(0));
      expect(a.distanceToKm(a), 0);
    });
  });

  group('PriceRange', () {
    test('cocok dengan harga termurah', () {
      expect(PriceRange.all.matches(5000), isTrue);
      expect(PriceRange.under10k.matches(9000), isTrue);
      expect(PriceRange.under10k.matches(10000), isFalse);
      expect(PriceRange.mid.matches(15000), isTrue);
      expect(PriceRange.mid.matches(25000), isFalse);
      expect(PriceRange.above20k.matches(25000), isTrue);
    });
  });
}
