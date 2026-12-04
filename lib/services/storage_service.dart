import 'dart:convert';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan lokal (SharedPreferences) untuk favorit, preferensi, dan
/// status onboarding. Semua key berada di [StorageKeys].
class StorageService {
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _instance async =>
      _prefs ??= await SharedPreferences.getInstance();

  // --- Onboarding ---
  Future<bool> isOnboardingCompleted() async {
    final SharedPreferences prefs = await _instance;
    return prefs.getBool(StorageKeys.onboardingCompleted) ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    final SharedPreferences prefs = await _instance;
    await prefs.setBool(StorageKeys.onboardingCompleted, value);
  }

  // --- Favorit ---
  Future<Set<String>> favoriteIds() async {
    final SharedPreferences prefs = await _instance;
    return (prefs.getStringList(StorageKeys.favorites) ?? const <String>[])
        .toSet();
  }

  Future<void> saveFavoriteIds(Iterable<String> ids) async {
    final SharedPreferences prefs = await _instance;
    await prefs.setStringList(
      StorageKeys.favorites,
      ids.toList(growable: false),
    );
  }

  // --- Profil ---
  Future<String?> userName() async {
    final SharedPreferences prefs = await _instance;
    return prefs.getString(StorageKeys.userName);
  }

  Future<void> saveUserName(String name) async {
    final SharedPreferences prefs = await _instance;
    await prefs.setString(StorageKeys.userName, name);
  }

  // --- Preferensi ---
  Future<bool> autoLocation() async {
    final SharedPreferences prefs = await _instance;
    return prefs.getBool(StorageKeys.autoLocation) ?? true;
  }

  Future<void> setAutoLocation(bool value) async {
    final SharedPreferences prefs = await _instance;
    await prefs.setBool(StorageKeys.autoLocation, value);
  }

  Future<bool> restaurantReminder() async {
    final SharedPreferences prefs = await _instance;
    return prefs.getBool(StorageKeys.restaurantReminder) ?? false;
  }

  Future<void> setRestaurantReminder(bool value) async {
    final SharedPreferences prefs = await _instance;
    await prefs.setBool(StorageKeys.restaurantReminder, value);
  }

  Future<bool?> begadangMode() async {
    final SharedPreferences prefs = await _instance;
    if (!prefs.containsKey(StorageKeys.begadangMode)) return null;
    return prefs.getBool(StorageKeys.begadangMode);
  }

  Future<void> setBegadangMode(bool? value) async {
    final SharedPreferences prefs = await _instance;
    if (value == null) {
      await prefs.remove(StorageKeys.begadangMode);
      return;
    }
    await prefs.setBool(StorageKeys.begadangMode, value);
  }

  // --- Lokasi terakhir ---
  Future<Coordinate?> savedOrigin() async {
    final SharedPreferences prefs = await _instance;
    final double? lat = prefs.getDouble(StorageKeys.originLat);
    final double? lng = prefs.getDouble(StorageKeys.originLng);
    if (lat == null || lng == null) return null;
    return Coordinate(latitude: lat, longitude: lng);
  }

  Future<void> saveOrigin(Coordinate? coordinate) async {
    final SharedPreferences prefs = await _instance;
    if (coordinate == null) {
      await prefs.remove(StorageKeys.originLat);
      await prefs.remove(StorageKeys.originLng);
      return;
    }
    await prefs.setDouble(StorageKeys.originLat, coordinate.latitude);
    await prefs.setDouble(StorageKeys.originLng, coordinate.longitude);
  }

  // --- Akun lokal & sesi (Fase 2, frontend-only) ---
  Future<List<Map<String, Object?>>> accounts() async {
    final SharedPreferences prefs = await _instance;
    return _decodeList(_safeString(prefs, StorageKeys.accounts));
  }

  Future<void> saveAccounts(List<Map<String, Object?>> accounts) async {
    final SharedPreferences prefs = await _instance;
    await prefs.setString(StorageKeys.accounts, jsonEncode(accounts));
  }

  Future<String?> sessionUserId() async {
    final SharedPreferences prefs = await _instance;
    return _safeString(prefs, StorageKeys.sessionUserId);
  }

  Future<void> saveSessionUserId(String? userId) async {
    final SharedPreferences prefs = await _instance;
    if (userId == null) {
      await prefs.remove(StorageKeys.sessionUserId);
      return;
    }
    await prefs.setString(StorageKeys.sessionUserId, userId);
  }

  Future<bool> isGuestSession() async {
    final SharedPreferences prefs = await _instance;
    return prefs.getBool(StorageKeys.guestSession) ?? false;
  }

  Future<void> setGuestSession(bool value) async {
    final SharedPreferences prefs = await _instance;
    if (!value) {
      await prefs.remove(StorageKeys.guestSession);
      return;
    }
    await prefs.setBool(StorageKeys.guestSession, true);
  }

  // --- Pesanan lokal ---
  Future<List<Map<String, Object?>>> orders() async {
    final SharedPreferences prefs = await _instance;
    return _decodeList(_safeString(prefs, StorageKeys.orders));
  }

  Future<void> saveOrders(List<Map<String, Object?>> orders) async {
    final SharedPreferences prefs = await _instance;
    await prefs.setString(StorageKeys.orders, jsonEncode(orders));
  }

  /// Baca string dengan aman (data lama/rusak bertipe lain tidak melempar).
  String? _safeString(SharedPreferences prefs, String key) {
    try {
      final Object? value = prefs.get(key);
      return value is String ? value : null;
    } catch (_) {
      return null;
    }
  }

  List<Map<String, Object?>> _decodeList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <Map<String, Object?>>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List<Object?>) return <Map<String, Object?>>[];
      return decoded
          .whereType<Map<Object?, Object?>>()
          .map(
            (Map<Object?, Object?> item) => item.map<String, Object?>(
              (Object? key, Object? value) =>
                  MapEntry<String, Object?>('$key', value),
            ),
          )
          .toList();
    } catch (_) {
      return <Map<String, Object?>>[];
    }
  }

  /// Debug / demo: hapus seluruh data lokal aplikasi.
  Future<void> clearAll() async {
    final SharedPreferences prefs = await _instance;
    for (final String key in <String>[
      StorageKeys.onboardingCompleted,
      StorageKeys.favorites,
      StorageKeys.userName,
      StorageKeys.autoLocation,
      StorageKeys.restaurantReminder,
      StorageKeys.originLat,
      StorageKeys.originLng,
      StorageKeys.accounts,
      StorageKeys.sessionUserId,
      StorageKeys.guestSession,
      StorageKeys.orders,
      StorageKeys.begadangMode,
    ]) {
      await prefs.remove(key);
    }
  }

  /// Ekspor isi penyimpanan (dipakai halaman Tentang untuk debugging).
  Future<String> debugDump() async {
    final SharedPreferences prefs = await _instance;
    final Map<String, Object?> data = <String, Object?>{
      for (final String key in prefs.getKeys()) key: prefs.get(key),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
