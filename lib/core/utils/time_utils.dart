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
}
