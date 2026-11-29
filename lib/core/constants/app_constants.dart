import 'package:mamyukk/models/coordinate.dart';

/// Identitas, spasi, radius, durasi, key penyimpanan, dan path aset.
///
/// Semua angka "sihir" dikumpulkan di sini agar konsisten dan mudah diubah.
abstract final class AppConstants {
  static const String appName = 'Mamyukk';
  static const String tagline = 'Laper? Mamyukk aja!';
  static const String appVersion = '1.0.0+1';
  static const String phaseLabel = 'Fase 2 · Frontend';
  static const String shortDescription =
      'Temukan warung makan, harga, dan kuliner terdekat di sekitarmu.';

  /// Label wajib untuk menandai bahwa data belum diverifikasi.
  static const String mockDataDisclaimer =
      'Data contoh untuk pengembangan. Belum terverifikasi.';
  static const String mockDataShort = 'Data contoh';
}

/// Skala spasi 4pt.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;

  /// Padding horizontal standar layar.
  static const double screenX = 20;

  /// Ruang bawah agar konten tidak tertutup bottom navigation.
  static const double bottomNavInset = 108;
}

/// Radius sudut claymorphism yang konsisten.
abstract final class AppRadius {
  static const double xs = 10;
  static const double sm = 14;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 30;
  static const double xxl = 36;
  static const double pill = 999;
}

/// Durasi animasi ringan (aman untuk perangkat low-end).
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 260);
  static const Duration slow = Duration(milliseconds: 420);
  static const Duration splash = Duration(milliseconds: 2200);
  static const Duration pageTransition = Duration(milliseconds: 300);
}

/// Key SharedPreferences.
abstract final class StorageKeys {
  /// Prefix semua key lokal — dipakai saat reset data pengguna.
  static const String prefix = 'mamyukk.';

  static const String onboardingCompleted = 'mamyukk.onboarding_completed';
  static const String favorites = 'mamyukk.favorites';
  static const String userName = 'mamyukk.user_name';
  static const String autoLocation = 'mamyukk.auto_location';
  static const String restaurantReminder = 'mamyukk.reminder';
  static const String originLat = 'mamyukk.origin_lat';
  static const String originLng = 'mamyukk.origin_lng';

  // --- Akun lokal (Fase 2) ---
  /// Daftar akun tersimpan (JSON array).
  static const String accounts = 'mamyukk.accounts';

  /// Sesi aktif: id akun yang sedang login.
  static const String sessionUserId = 'mamyukk.session_user';

  /// Penanda pengguna memilih masuk sebagai tamu.
  static const String guestSession = 'mamyukk.guest_session';

  /// Riwayat pesanan lokal (JSON array).
  static const String orders = 'mamyukk.orders';

  /// Override manual Mode Begadang (opsional; default mengikuti jam 21:00–04:00).
  static const String begadangMode = 'mamyukk.begadang_mode';
}

/// Nilai default (dipakai saat lokasi belum tersedia / mode demo).
abstract final class AppDefaults {
  static const String city = 'Purwokerto, Jawa Tengah';
  static const String areaLabel = 'Purwokerto';
  static const double latitude = -7.4249;
  static const double longitude = 109.2396;
  static const Coordinate coordinate = Coordinate(
    latitude: latitude,
    longitude: longitude,
  );
  static const String guestName = 'Foodies';
}

/// Path aset gambar (ilustrasi clay + foto contoh) & audio animasi.
abstract final class AppAssets {
  static const String mascot = 'assets/images/mascot_logo.png';
  static const String splashLogoSound = 'assets/audio/splash_logo_chime.wav';
  static const String onboardingNearby = 'assets/images/onboarding_nearby.png';
  static const String onboardingBudget = 'assets/images/onboarding_budget.png';
  static const String onboardingExplore =
      'assets/images/onboarding_explore.png';

  static const String foodBakso = 'assets/images/food_bakso.jpg';
  static const String foodMieAyam = 'assets/images/food_mie_ayam.jpg';
  static const String foodNasiGoreng = 'assets/images/food_nasi_goreng.jpg';
  static const String foodAyamGeprek = 'assets/images/food_ayam_geprek.jpg';
  static const String foodSate = 'assets/images/food_sate.jpg';
  static const String foodSoto = 'assets/images/food_soto.jpg';

  /// Pilihan foto untuk form "Tambah Warung" (demo, tanpa upload server).
  static const List<String> samplePhotos = <String>[
    foodBakso,
    foodMieAyam,
    foodNasiGoreng,
    foodAyamGeprek,
    foodSate,
    foodSoto,
  ];
}
