import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/utils/formatters.dart';

void main() {
  group('Formatters.rupiah', () {
    test('format ribuan dengan titik', () {
      expect(Formatters.rupiah(0), 'Rp 0');
      expect(Formatters.rupiah(9500), 'Rp 9.500');
      expect(Formatters.rupiah(15000), 'Rp 15.000');
      expect(Formatters.rupiah(1250000), 'Rp 1.250.000');
    });

    test('nilai negatif', () {
      expect(Formatters.rupiah(-2000), '-Rp 2.000');
    });
  });

  group('Formatters.rupiahCompact', () {
    test('ringkas untuk chip', () {
      expect(Formatters.rupiahCompact(8000), '8rb');
      expect(Formatters.rupiahCompact(12500), '12,5rb');
      expect(Formatters.rupiahCompact(2000000), '2jt');
      expect(Formatters.rupiahCompact(750), '750');
    });
  });

  group('Formatters.priceRange', () {
    test('rentang harga', () {
      expect(Formatters.priceRange(8000, 15000), 'Rp 8.000 – Rp 15.000');
      expect(Formatters.priceRange(8000, 0), 'Rp 8.000');
      expect(Formatters.priceRange(8000, 8000), 'Rp 8.000');
    });
  });

  group('Formatters.distance', () {
    test('meter di bawah 1 km', () {
      expect(Formatters.distance(0.42), '420 m');
      expect(Formatters.distance(0.004), '10 m');
    });

    test('kilometer dengan koma Indonesia', () {
      expect(Formatters.distance(1.24), '1,2 km');
      expect(Formatters.distance(12.6), '13 km');
    });

    test('nilai tidak valid', () {
      expect(Formatters.distance(double.nan), '-');
    });
  });

  group('Formatters lain', () {
    test('greeting mengikuti jam', () {
      expect(Formatters.greeting(DateTime(2026, 1, 1, 6)), 'Selamat pagi');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 13)), 'Selamat siang');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 17)), 'Selamat sore');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 22)), 'Selamat malam');
    });

    test('initials', () {
      expect(Formatters.initials('Rani Putri'), 'RP');
      expect(Formatters.initials('Budi'), 'B');
      expect(Formatters.initials('   '), 'M');
    });

    test('clock helpers', () {
      expect(Formatters.clockLabel('08:30'), '08.30');
      expect(Formatters.clockFromMinutes(510), '08.30');
      expect(Formatters.rating(4.666), '4,7');
    });
  });
}
