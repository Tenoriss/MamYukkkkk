/// Format angka & teks ala Indonesia (tanpa dependency `intl`).
abstract final class Formatters {
  /// `15000` -> `Rp 15.000`
  static String rupiah(int value) {
    final bool negative = value < 0;
    final String digits = value.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return '${negative ? '-' : ''}Rp $buffer';
  }

  /// `15000` -> `15rb` (dipakai pada kartu kecil / chip).
  static String rupiahCompact(int value) {
    if (value >= 1000000) {
      return '${decimal(value / 1000000, digits: value % 1000000 == 0 ? 0 : 1)}jt';
    }
    if (value >= 1000) {
      return '${decimal(value / 1000, digits: value % 1000 == 0 ? 0 : 1)}rb';
    }
    return value.toString();
  }

  /// `8000, 15000` -> `Rp 8.000 – Rp 15.000`
  static String priceRange(int min, int max) {
    if (max <= 0 || max == min) {
      return rupiah(min);
    }
    return '${rupiah(min)} – ${rupiah(max)}';
  }

  /// `0.42` -> `420 m`, `1.24` -> `1,2 km`, `12.6` -> `13 km`
  static String distance(double kilometers) {
    if (kilometers.isNaN || kilometers < 0) {
      return '-';
    }
    if (kilometers < 1) {
      final int meters = (kilometers * 1000).round();
      return '${meters < 10 ? 10 : meters} m';
    }
    if (kilometers < 10) {
      return '${decimal(kilometers, digits: 1)} km';
    }
    return '${kilometers.round()} km';
  }

  /// Angka desimal dengan koma (gaya Indonesia).
  static String decimal(double value, {int digits = 1}) {
    final String text = value.toStringAsFixed(digits);
    return text.replaceAll('.', ',');
  }

  /// `4.666` -> `4,7`
  static String rating(double value) => decimal(value, digits: 1);

  /// `480` -> `08.00` (menit sejak tengah malam)
  static String clockFromMinutes(int minutes) {
    final int safe = minutes % (24 * 60);
    final String hour = (safe ~/ 60).toString().padLeft(2, '0');
    final String minute = (safe % 60).toString().padLeft(2, '0');
    return '$hour.$minute';
  }

  /// `"08:00"` -> `08.00`
  static String clockLabel(String raw) => raw.replaceAll(':', '.');

  /// Sapaan berdasarkan jam perangkat.
  static String greeting(DateTime time) {
    final int hour = time.hour;
    if (hour < 4) return 'Selamat malam';
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  /// Inisial nama untuk avatar. `"Rani Putri"` -> `"RP"`.
  static String initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }

  /// Waktu relatif singkat untuk riwayat pesanan.
  ///
  /// `now` bisa diinjeksi agar hasilnya deterministik saat diuji.
  static String relativeTime(DateTime time, {DateTime? now}) {
    final DateTime current = now ?? DateTime.now();
    final Duration diff = current.difference(time);
    if (diff.isNegative) return 'Baru saja';
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return dayMonth(time);
  }

  /// `DateTime(2026, 3, 9)` -> `"9 Mar 2026"`.
  static String dayMonth(DateTime time) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${time.day} ${months[time.month - 1]} ${time.year}';
  }

  /// Menggabungkan label dengan pemisah titik tengah.
  static String dotJoin(List<String> parts) =>
      parts.where((String part) => part.trim().isNotEmpty).join(' · ');
}
