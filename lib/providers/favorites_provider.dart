import 'dart:async';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/services/storage_service.dart';

/// Favorit warung yang disimpan lokal (SharedPreferences).
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider({StorageService? storage})
    : _storage = storage ?? StorageService();

  final StorageService _storage;
  Set<String> _ids = <String>{};
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  int get count => _ids.length;
  bool get isEmpty => _ids.isEmpty;
  Set<String> get ids => Set<String>.unmodifiable(_ids);

  bool isFavorite(String id) => _ids.contains(id);

  Future<void> load() async {
    _ids = await _storage.favoriteIds();
    _isLoaded = true;
    notifyListeners();
  }

  /// Menambah/menghapus favorit. Mengembalikan status favorit terbaru.
  Future<bool> toggle(String id) async {
    final bool nowFavorite = !_ids.remove(id);
    if (nowFavorite) _ids.add(id);
    notifyListeners();
    await _storage.saveFavoriteIds(_ids);
    return nowFavorite;
  }

  Future<void> remove(String id) async {
    if (!_ids.remove(id)) return;
    notifyListeners();
    await _storage.saveFavoriteIds(_ids);
  }

  Future<void> clear() async {
    if (_ids.isEmpty) return;
    _ids = <String>{};
    notifyListeners();
    await _storage.saveFavoriteIds(_ids);
  }
}
