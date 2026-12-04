import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:mamyukk/models/user_account.dart';
import 'package:mamyukk/services/storage_service.dart';

/// Kesalahan autentikasi dengan pesan siap tampil di UI.
class AuthException implements Exception {
  const AuthException(this.message, {this.field});

  /// Pesan ramah pengguna (Bahasa Indonesia).
  final String message;

  /// Field yang bermasalah: `name`, `email`, `password`, atau null.
  final String? field;

  @override
  String toString() => 'AuthException($message)';
}

/// Kontrak autentikasi.
///
/// UI hanya bergantung pada interface ini sehingga Fase 3 (backend PHP) cukup
/// membuat `ApiAuthRepository` tanpa mengubah screen.
abstract class AuthRepository {
  Future<UserAccount?> restoreSession();
  Future<UserAccount> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<UserAccount> signIn({required String email, required String password});
  Future<UserAccount> updateName(String name);
  Future<void> continueAsGuest();
  Future<bool> isGuest();
  Future<void> signOut();
}

/// Implementasi **lokal** (frontend-only) memakai SharedPreferences.
///
/// Catatan keamanan: password di-hash SHA-256 + salt acak per akun, tetapi data
/// tetap berada di perangkat dan bisa dibaca aplikasi lain yang root. Ini **bukan**
/// autentikasi produksi — hanya agar alur UI/logika bisa diuji tanpa backend.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository({StorageService? storage, Random? random})
    : _storage = storage ?? StorageService(),
      _random = random ?? Random.secure();

  final StorageService _storage;
  final Random _random;

  static const int _saltBytes = 16;
  static const String _sessionKey = 'session';

  @override
  Future<UserAccount?> restoreSession() async {
    final String? userId = await _storage.sessionUserId();
    if (userId == null) return null;
    final List<Map<String, Object?>> accounts = await _storage.accounts();
    for (final Map<String, Object?> raw in accounts) {
      if (raw['id'] == userId) return UserAccount.fromJson(raw);
    }
    return null;
  }

  @override
  Future<bool> isGuest() => _storage.isGuestSession();

  @override
  Future<void> continueAsGuest() async {
    await _storage.saveSessionUserId(null);
    await _storage.setGuestSession(true);
  }

  @override
  Future<UserAccount> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final String cleanName = name.trim();
    final String cleanEmail = normalizeEmail(email);
    final List<Map<String, Object?>> accounts = await _storage.accounts();

    final bool exists = accounts.any(
      (Map<String, Object?> account) => account['email'] == cleanEmail,
    );
    if (exists) {
      throw const AuthException(
        'Email ini sudah terdaftar. Coba masuk saja.',
        field: 'email',
      );
    }

    final String salt = _newSalt();
    final UserAccount account = UserAccount(
      id: 'usr-${DateTime.now().microsecondsSinceEpoch}',
      name: cleanName,
      email: cleanEmail,
      createdAt: DateTime.now(),
    );

    accounts.add(<String, Object?>{
      ...account.toJson(),
      'salt': salt,
      'passwordHash': hashPassword(password, salt),
      'sessionKey': _sessionKey,
    });
    await _storage.saveAccounts(accounts);
    await _storage.saveSessionUserId(account.id);
    await _storage.setGuestSession(false);
    return account;
  }

  @override
  Future<UserAccount> signIn({
    required String email,
    required String password,
  }) async {
    final String cleanEmail = normalizeEmail(email);
    final List<Map<String, Object?>> accounts = await _storage.accounts();

    for (final Map<String, Object?> raw in accounts) {
      if (raw['email'] != cleanEmail) continue;
      final String salt = raw['salt'] as String? ?? '';
      final String expected = raw['passwordHash'] as String? ?? '';
      if (hashPassword(password, salt) != expected) {
        throw const AuthException(
          'Password salah. Periksa lagi ya.',
          field: 'password',
        );
      }
      final UserAccount account = UserAccount.fromJson(raw);
      await _storage.saveSessionUserId(account.id);
      await _storage.setGuestSession(false);
      return account;
    }

    throw const AuthException(
      'Email belum terdaftar. Daftar dulu, yuk.',
      field: 'email',
    );
  }

  @override
  Future<UserAccount> updateName(String name) async {
    final String cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw const AuthException('Nama wajib diisi.', field: 'name');
    }
    final String? userId = await _storage.sessionUserId();
    if (userId == null) {
      throw const AuthException('Belum ada sesi masuk.');
    }
    final List<Map<String, Object?>> accounts = await _storage.accounts();
    for (int i = 0; i < accounts.length; i++) {
      final Map<String, Object?> raw = accounts[i];
      if (raw['id'] != userId) continue;
      final UserAccount updated = UserAccount.fromJson(
        raw,
      ).copyWith(name: cleanName);
      accounts[i] = <String, Object?>{...raw, ...updated.toJson()};
      await _storage.saveAccounts(accounts);
      return updated;
    }
    throw const AuthException('Akun tidak ditemukan.');
  }

  @override
  Future<void> signOut() async {
    await _storage.saveSessionUserId(null);
    await _storage.setGuestSession(false);
  }

  /// Normalisasi email: trim + lowercase.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  /// Hash password dengan SHA-256 + salt (bukan algoritma khusus password;
  /// cukup untuk menyembunyikan plaintext di penyimpanan lokal demo).
  static String hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt|$password|mamyukk')).toString();

  String _newSalt() {
    final List<int> bytes = List<int>.generate(
      _saltBytes,
      (_) => _random.nextInt(256),
    );
    return base64UrlEncode(bytes);
  }
}
