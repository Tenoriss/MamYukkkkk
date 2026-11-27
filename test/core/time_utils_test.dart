import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/utils/time_utils.dart';

void main() {
  final DateTime pagi = DateTime(2026, 11, 27, 7, 30);
  final DateTime siang = DateTime(2026, 11, 27, 12, 0);
  final DateTime malam = DateTime(2026, 11, 27, 23, 30);
  final DateTime diniHari = DateTime(2026, 11, 27, 1, 0);

  group('TimeUtils.parseMinutes', () {
    test('format valid', () {
      expect(TimeUtils.parseMinutes('08:30'), 510);
      expect(TimeUtils.parseMinutes('00:00'), 0);
      expect(TimeUtils.parseMinutes('23:59'), 1439);
    });

    test('format tidak valid', () {
      expect(TimeUtils.parseMinutes('8.30'), isNull);
      expect(TimeUtils.parseMinutes('25:00'), isNull);
      expect(TimeUtils.parseMinutes('abc'), isNull);
    });
  });

  group('TimeUtils.isOpenAt', () {
    test('jam normal 09:00-21:00', () {
      expect(
        TimeUtils.isOpenAt(open: '09:00', close: '21:00', at: siang),
        isTrue,
      );
      expect(
        TimeUtils.isOpenAt(open: '09:00', close: '21:00', at: malam),
        isFalse,
      );
    });

    test('jam lewat tengah malam 17:00-02:00', () {
      expect(
        TimeUtils.isOpenAt(open: '17:00', close: '02:00', at: malam),
        isTrue,
      );
      expect(
        TimeUtils.isOpenAt(open: '17:00', close: '02:00', at: diniHari),
        isTrue,
      );
      expect(
        TimeUtils.isOpenAt(open: '17:00', close: '02:00', at: siang),
        isFalse,
      );
    });

    test('buka 24 jam bila jam sama', () {
      expect(
        TimeUtils.isOpenAt(open: '00:00', close: '00:00', at: pagi),
        isTrue,
      );
    });

    test('warung pagi 06:00-13:00', () {
      expect(
        TimeUtils.isOpenAt(open: '06:00', close: '13:00', at: pagi),
        isTrue,
      );
      expect(
        TimeUtils.isOpenAt(open: '06:00', close: '13:00', at: malam),
        isFalse,
      );
    });
  });

  test('hoursLabel memakai titik', () {
    expect(TimeUtils.hoursLabel('09:00', '21:00'), '09.00 – 21.00');
  });

  group('TimeUtils.isBegadangHour & isOpenForBegadang', () {
    test('jam begadang 21:00 sampai sebelum 04:00 pagi', () {
      expect(TimeUtils.isBegadangHour(DateTime(2026, 11, 27, 21, 0)), isTrue);
      expect(TimeUtils.isBegadangHour(DateTime(2026, 11, 27, 23, 30)), isTrue);
      expect(TimeUtils.isBegadangHour(DateTime(2026, 11, 27, 2, 15)), isTrue);
      expect(TimeUtils.isBegadangHour(DateTime(2026, 11, 27, 4, 0)), isFalse);
      expect(TimeUtils.isBegadangHour(DateTime(2026, 11, 27, 20, 59)), isFalse);
    });

    test('mendeteksi warung yang buka pada rentang 21:00–04:00', () {
      expect(
        TimeUtils.isOpenForBegadang(open: '17:00', close: '02:00'),
        isTrue,
      );
      expect(
        TimeUtils.isOpenForBegadang(open: '10:00', close: '23:00'),
        isTrue,
      );
      expect(
        TimeUtils.isOpenForBegadang(open: '06:00', close: '13:00'),
        isFalse,
      );
    });
  });
}
