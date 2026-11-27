import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/user_account.dart';
import 'package:mamyukk/services/auth_repository.dart';

/// Status alur autentikasi.
enum AuthStatus {
  /// Belum dicek (mis. saat splash).
  unknown,
  loading,
  signedOut,
  guest,
  signedIn,
}

/// State akun: login, daftar, tamu, dan keluar.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
    : _repository = repository ?? LocalAuthRepository();

  final AuthRepository _repository;

  AuthStatus _status = AuthStatus.unknown;
  UserAccount? _account;
  String? _errorMessage;
  String? _errorField;

  AuthStatus get status => _status;
  UserAccount? get account => _account;
  String? get errorMessage => _errorMessage;
  String? get errorField => _errorField;
  bool get isLoading => _status == AuthStatus.loading;
  bool get isSignedIn => _status == AuthStatus.signedIn && _account != null;
  bool get isGuest => _status == AuthStatus.guest;

  /// Tamu tetap bisa menjelajah, tapi tidak bisa memesan.
  bool get canBrowse => isSignedIn || isGuest;

  String get displayName => _account?.name ?? 'Tamu';

  Future<void>? _initializing;

  /// Dipanggil sekali saat aplikasi dibuka (idempoten — aman dipanggil ulang).
  Future<void> initialize() => _initializing ??= _initialize();

  /// Menunggu pemulihan sesi selesai (dipakai splash sebelum navigasi).
  Future<void> ensureReady() => initialize();

  Future<void> _initialize() async {
    final UserAccount? restored = await _repository.restoreSession();
    if (restored != null) {
      _account = restored;
      _status = AuthStatus.signedIn;
    } else if (await _repository.isGuest()) {
      _status = AuthStatus.guest;
    } else {
      _status = AuthStatus.signedOut;
    }
    notifyListeners();
  }

  /// Masuk sebagai tamu (tanpa akun).
  Future<void> continueAsGuest() async {
    await _repository.continueAsGuest();
    _account = null;
    _status = AuthStatus.guest;
    _clearError();
    notifyListeners();
  }

  /// Daftar akun baru lalu langsung login.
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return _run(() async {
      final UserAccount account = await _repository.signUp(
        name: name,
        email: email,
        password: password,
      );
      _account = account;
      _status = AuthStatus.signedIn;
    });
  }

  Future<bool> signIn({required String email, required String password}) async {
    return _run(() async {
      final UserAccount account = await _repository.signIn(
        email: email,
        password: password,
      );
      _account = account;
      _status = AuthStatus.signedIn;
    });
  }

  Future<void> updateName(String name) async {
    final String trimmed = name.trim();
    if (trimmed.isEmpty || _account == null || trimmed == _account!.name) {
      return;
    }
    final UserAccount updated = await _repository.updateName(trimmed);
    _account = updated;
    notifyListeners();
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _account = null;
    _status = AuthStatus.signedOut;
    _clearError();
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null && _errorField == null) return;
    _clearError();
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _status = AuthStatus.loading;
    _clearError();
    notifyListeners();
    try {
      await action();
      _status = AuthStatus.signedIn;
      notifyListeners();
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      _errorField = error.field;
      _status = AuthStatus.signedOut;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan. Coba lagi ya.';
      _status = AuthStatus.signedOut;
      notifyListeners();
      return false;
    }
  }

  void _clearError() {
    _errorMessage = null;
    _errorField = null;
  }
}
