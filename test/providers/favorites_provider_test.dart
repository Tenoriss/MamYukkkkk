import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('load membaca favorit dari SharedPreferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'mamyukk.favorites': <String>['w01', 'w03'],
    });
    final FavoritesProvider provider = FavoritesProvider(
      storage: StorageService(),
    );
    await provider.load();
    expect(provider.count, 2);
    expect(provider.isFavorite('w01'), isTrue);
  });

  test('toggle menambah dan menghapus favorit', () async {
    final FavoritesProvider provider = FavoritesProvider(
      storage: StorageService(),
    );
    await provider.load();

    expect(await provider.toggle('w05'), isTrue);
    expect(provider.isFavorite('w05'), isTrue);

    expect(await provider.toggle('w05'), isFalse);
    expect(provider.isFavorite('w05'), isFalse);
  });

  test('favorit tersimpan permanen untuk sesi berikutnya', () async {
    final FavoritesProvider first = FavoritesProvider(
      storage: StorageService(),
    );
    await first.load();
    await first.toggle('w07');

    final FavoritesProvider second = FavoritesProvider(
      storage: StorageService(),
    );
    await second.load();
    expect(second.isFavorite('w07'), isTrue);
  });

  test('clear menghapus semua favorit', () async {
    final FavoritesProvider provider = FavoritesProvider(
      storage: StorageService(),
    );
    await provider.load();
    await provider.toggle('w01');
    await provider.toggle('w02');
    await provider.clear();
    expect(provider.isEmpty, isTrue);
  });
}
