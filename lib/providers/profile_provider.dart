import 'dart:async';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/time_utils.dart';
import 'package:mamyukk/models/user_profile.dart';
import 'package:mamyukk/services/storage_service.dart';

/// Profil ringan & preferensi aplikasi (tanpa autentikasi pada Fase 1).
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({StorageService? storage})
    : _storage = storage ?? StorageService();

  final StorageService _storage;

  String _name = AppDefaults.guestName;
  bool _autoLocation = true;
  bool _reminder = false;
  bool? _begadangOverride;
  bool _isLoaded = false;

  String get name => _name;
  bool get autoLocation => _autoLocation;
  bool get reminder => _reminder;
  bool get isLoaded => _isLoaded;

  /// Override simulasi jam untuk keperluan demo ke dosen di siang hari
  /// (diaktifkan lewat ketuk 3x pada baris Mode Begadang di halaman Profil).
  bool? _demoBegadangSimulation;
  int _demoTapCount = 0;
  DateTime? _lastDemoTap;

  /// Apakah waktu saat ini berada di rentang jam begadang (21:00 – 04:00 pagi)
  /// atau sedang dalam mode simulasi demo dosen.
  bool get isBegadangTime =>
      _demoBegadangSimulation ?? TimeUtils.isBegadangHour(DateTime.now());

  bool get isDemoSimulationActive => _demoBegadangSimulation != null;

  /// Mencatat ketukan pada baris Mode Begadang di Profil; bila diketuk 3x cepat,
  /// mengaktifkan/mematikan simulasi jam 22:00 untuk demo dosen dan mengembalikan `true`.
  bool registerSecretDemoTap() {
    final DateTime now = DateTime.now();
    if (_lastDemoTap == null ||
        now.difference(_lastDemoTap!) > const Duration(milliseconds: 1200)) {
      _demoTapCount = 1;
    } else {
      _demoTapCount++;
    }
    _lastDemoTap = now;

    if (_demoTapCount >= 3) {
      _demoTapCount = 0;
      toggleDemoBegadangSimulation();
      return true;
    }
    return false;
  }

  /// Mengaktifkan/mematikan simulasi jam 22:00 untuk demo ke dosen di siang hari.
  void toggleDemoBegadangSimulation() {
    if (_demoBegadangSimulation == null) {
      _demoBegadangSimulation = !TimeUtils.isBegadangHour(DateTime.now());
    } else {
      _demoBegadangSimulation = null;
    }
    notifyListeners();
  }

  /// Mode Begadang terkunci di luar jam 21:00 – 04:00 pagi.
  bool get isBegadangLocked => !isBegadangTime;

  /// Status Mode Begadang (mode gelap claymorphism).
  /// Sepenuhnya otomatis mengikuti jam:
  /// - Jam 21:00 – 04:00 pagi: otomatis gelap (`true`) dan fitur Mode Begadang terbuka.
  /// - Di luar jam itu (04:00 – 20:59): otomatis terang (`false`) dan Mode Begadang terkunci.
  bool get begadangMode => isBegadangTime;

  UserProfile get profile => UserProfile(name: _name);

  Future<void> load() async {
    _name = await _storage.userName() ?? AppDefaults.guestName;
    _autoLocation = await _storage.autoLocation();
    _reminder = await _storage.restaurantReminder();
    final bool? savedBegadang = await _storage.begadangMode();
    _begadangOverride = isBegadangTime ? (savedBegadang ?? true) : false;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setName(String value) async {
    final String trimmed = value.trim();
    if (trimmed.isEmpty || trimmed == _name) return;
    _name = trimmed;
    notifyListeners();
    await _storage.saveUserName(trimmed);
  }

  Future<void> setAutoLocation(bool value) async {
    if (_autoLocation == value) return;
    _autoLocation = value;
    notifyListeners();
    await _storage.setAutoLocation(value);
  }

  Future<void> setReminder(bool value) async {
    if (_reminder == value) return;
    _reminder = value;
    notifyListeners();
    await _storage.setRestaurantReminder(value);
  }

  Future<bool> setBegadangMode(bool value) async {
    if (value && !isBegadangTime) {
      // Terkunci di luar jam 21:00 – 04:00 pagi
      _begadangOverride = false;
      notifyListeners();
      return false;
    }
    if (_begadangOverride == value) return true;
    _begadangOverride = value;
    notifyListeners();
    await _storage.setBegadangMode(value);
    return true;
  }

  /// Menandai onboarding belum selesai (untuk demo ulang alur).
  Future<void> resetOnboarding() => _storage.setOnboardingCompleted(false);

  /// Menghapus seluruh data lokal (favorit, nama, preferensi).
  Future<void> resetAllLocalData() async {
    await _storage.clearAll();
    _name = AppDefaults.guestName;
    _autoLocation = true;
    _reminder = false;
    _begadangOverride = null;
    notifyListeners();
  }
}
