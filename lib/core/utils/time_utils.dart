import 'package:mamyukk/core/utils/formatters.dart';

/// Utilitas jam operasional warung.
abstract final class TimeUtils {
  /// `"08:30"` -> `510`. Mengembalikan null jika format tidak valid.
  static int? parseMinutes(String value) {
    final List<String> parts = value.split(':');
    if (parts.length != 2) return null;
    final int? hour = int.tryParse(parts[0].trim());
    final int? minute = int.tryParse(parts[1].trim());
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 24 || minute < 0 || minute > 59) return null;
    return hour * 60 + minute;
  }

  /// Apakah warung buka pada waktu [at] (mendukung jam lewat tengah malam).
  static bool isOpenAt({
    required String open,
    required String close,
    required DateTime at,
  }) {
    final int? openMinutes = parseMinutes(open);
    final int? closeMinutes = parseMinutes(close);
    if (openMinutes == null || closeMinutes == null) return false;
    final int now = at.hour * 60 + at.minute;
    if (openMinutes == closeMinutes) return true; // buka 24 jam
    if (openMinutes < closeMinutes) {
      return now >= openMinutes && now < closeMinutes;
    }
    // contoh: 17:00 - 02:00
    return now >= openMinutes || now < closeMinutes;
  }

  /// Label jam operasional: `08.00 – 21.00`.
  static String hoursLabel(String open, String close) =>
      '${Formatters.clockLabel(open)} – ${Formatters.clockLabel(close)}';

  /// Status buka/tutup beserta saran teks pendek.
  static String statusLabel({
    required String open,
    required String close,
    required DateTime at,
  }) {
    return isOpenAt(open: open, close: close, at: at)
        ? 'Buka sekarang'
        : 'Tutup';
  }

  /// Apakah waktu [at] berada pada jam begadang malam (21:00 – 04:00 pagi).
  static bool isBegadangHour(DateTime at) {
    return at.hour >= 21 || at.hour < 4;
  }

  /// Apakah warung masih beroperasi pada rentang jam begadang (21:00 – 04:00).
  static bool isOpenForBegadang({
    required String open,
    required String close,
  }) {
    const List<(int, int)> checkPoints = <(int, int)>[
      (21, 15),
      (22, 0),
      (23, 0),
      (0, 30),
      (2, 0),
      (3, 30),
    ];
    for (final (int h, int m) in checkPoints) {
      if (isOpenAt(
        open: open,
        close: close,
        at: DateTime(2026, 1, 1, h, m),
      )) {
        return true;
      }
    }
    return false;
  }

  /// Apakah warung buka larut malam (≥ 23:00 atau lewat tengah malam).
  static bool isOpenLateNight({
    required String open,
    required String close,
  }) {
    const List<(int, int)> latePoints = <(int, int)>[
      (22, 45),
      (23, 15),
      (0, 30),
      (1, 30),
    ];
    for (final (int h, int m) in latePoints) {
      if (isOpenAt(
        open: open,
        close: close,
        at: DateTime(2026, 1, 1, h, m),
      )) {
        return true;
      }
    }
    return false;
  }
}
