import 'package:mamyukk/core/utils/distance_utils.dart';

/// Validasi form (sisi frontend) dengan pesan berbahasa Indonesia.
abstract final class Validators {
  static String? required(String? value, {String field = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field wajib diisi.';
    }
    return null;
  }

  static String? minLength(
    String? value,
    int min, {
    String field = 'Kolom ini',
  }) {
    final String? requiredError = required(value, field: field);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < min) {
      return '$field minimal $min karakter.';
    }
    return null;
  }

  static String? maxLength(
    String? value,
    int max, {
    String field = 'Kolom ini',
  }) {
    if (value != null && value.trim().length > max) {
      return '$field maksimal $max karakter.';
    }
    return null;
  }

  // --- Akun (Fase 2) ---
  static final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  /// Nama pengguna: 2–40 karakter, tidak hanya angka.
  static String? accountName(String? value) {
    final String? lengthError = minLength(value, 2, field: 'Nama');
    if (lengthError != null) return lengthError;
    if (value!.trim().length > 40) return 'Nama maksimal 40 karakter.';
    if (RegExp(r'^[0-9\s]+$').hasMatch(value.trim())) {
      return 'Nama tidak boleh hanya angka.';
    }
    return null;
  }

  /// Email sederhana (cukup untuk validasi frontend).
  static String? email(String? value) {
    final String? requiredError = required(value, field: 'Email');
    if (requiredError != null) return requiredError;
    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Format email belum benar (contoh: nama@email.com).';
    }
    return null;
  }

  /// Password minimal 8 karakter.
  static String? password(String? value) {
    final String? lengthError = minLength(value, 8, field: 'Password');
    if (lengthError != null) return lengthError;
    if (value!.trim().length > 64) return 'Password maksimal 64 karakter.';
    return null;
  }

  /// Konfirmasi password harus sama.
  static String? passwordConfirm(String? value, String password) {
    final String? requiredError = required(value, field: 'Konfirmasi password');
    if (requiredError != null) return requiredError;
    if (value!.trim() != password.trim()) {
      return 'Konfirmasi password belum sama.';
    }
    return null;
  }

  static String? warungName(String? value) =>
      minLength(value, 3, field: 'Nama warung');

  static String? address(String? value) => minLength(value, 8, field: 'Alamat');

  static String? description(String? value) =>
      minLength(value, 20, field: 'Deskripsi');

  /// Harga: angka > 0.
  static String? price(String? value, {String field = 'Harga'}) {
    final String? requiredError = required(value, field: field);
    if (requiredError != null) return requiredError;
    final int? parsed = int.tryParse(value!.trim().replaceAll('.', ''));
    if (parsed == null) return '$field harus berupa angka.';
    if (parsed <= 0) return '$field harus lebih dari 0.';
    if (parsed > 5000000) {
      return '$field tidak masuk akal (maks. Rp 5.000.000).';
    }
    return null;
  }

  static String? latitude(String? value) {
    final String? requiredError = required(value, field: 'Latitude');
    if (requiredError != null) return requiredError;
    final double? parsed = double.tryParse(value!.trim().replaceAll(',', '.'));
    if (parsed == null) return 'Latitude harus berupa angka (contoh: -7.4249).';
    if (parsed < -90 || parsed > 90) {
      return 'Latitude harus di antara -90 dan 90.';
    }
    return null;
  }

  static String? longitude(String? value) {
    final String? requiredError = required(value, field: 'Longitude');
    if (requiredError != null) return requiredError;
    final double? parsed = double.tryParse(value!.trim().replaceAll(',', '.'));
    if (parsed == null) {
      return 'Longitude harus berupa angka (contoh: 109.2396).';
    }
    if (parsed < -180 || parsed > 180) {
      return 'Longitude harus di antara -180 dan 180.';
    }
    return null;
  }

  /// Validasi pasangan koordinat agar tidak berada di tengah laut (0,0).
  static String? coordinatePair(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) return null;
    if (!GeoUtils.isValidCoordinate(latitude, longitude)) {
      return 'Koordinat tidak valid. Pastikan titik berada di lokasi warung.';
    }
    return null;
  }

  /// `"15.000"` -> `15000`
  static int? toInt(String? value) {
    if (value == null) return null;
    return int.tryParse(value.trim().replaceAll('.', '').replaceAll(',', ''));
  }

  /// `"-7,4249"` -> `-7.4249`
  static double? toDouble(String? value) {
    if (value == null) return null;
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }
}
