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

  /// Apakah waktu saat ini berada di rentang jam begadang (21:00 – 04:00 pagi).
  bool get isBegadangTime => TimeUtils.isBegadangHour(DateTime.now());

  /// Mode Begadang terkunci di luar jam 21:00 – 04:00 pagi.
  bool get isBegadangLocked => !isBegadangTime;

  /// Status Mode Begadang (mode gelap claymorphism).
  /// - Di luar jam begadang (04:00 – 20:59): selalu `false` (hanya tampilan terang,
  ///   Mode Begadang terkunci sampai jam 21:00).
  /// - Di dalam jam begadang (21:00 – 04:00): hanya menjadi gelap (`true`) ketika
  ///   pengguna sudah masuk / mengaktifkan Mode Begadang.
  bool get begadangMode => isBegadangTime && (_begadangOverride ?? false);

  UserProfile get profile => UserProfile(name: _name);

  Future<void> load() async {
    _name = await _storage.userName() ?? AppDefaults.guestName;
    _autoLocation = await _storage.autoLocation();
    _reminder = await _storage.restaurantReminder();
    // Mulai dalam tampilan terang; bila di luar jam 21:00-04:00 pastikan reset ke false
    final bool? savedBegadang = await _storage.begadangMode();
    _begadangOverride = isBegadangTime ? (savedBegadang ?? false) : false;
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
