import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('default nilai kosong saat pertama kali dibuka', () async {
    final StorageService storage = StorageService();
    expect(await storage.isOnboardingCompleted(), isFalse);
    expect(await storage.favoriteIds(), isEmpty);
    expect(await storage.savedOrigin(), isNull);
    expect(await storage.userName(), isNull);
  });

  test('onboarding tersimpan permanen', () async {
    final StorageService storage = StorageService();
    await storage.setOnboardingCompleted(true);
    // Instance baru = simulasi aplikasi dibuka ulang.
    expect(await StorageService().isOnboardingCompleted(), isTrue);
  });

  test('favorit bertahan setelah aplikasi ditutup (instance baru)', () async {
    final StorageService storage = StorageService();
    await storage.saveFavoriteIds(<String>['w01', 'w06']);

    final Set<String> reloaded = await StorageService().favoriteIds();
    expect(reloaded, containsAll(<String>['w01', 'w06']));
    expect(reloaded.length, 2);
  });

  test('koordinat terakhir tersimpan & bisa dihapus', () async {
    final StorageService storage = StorageService();
    await storage.saveOrigin(
      const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );

    final Coordinate? saved = await StorageService().savedOrigin();
    expect(saved?.latitude, closeTo(-7.4249, 1e-9));
    expect(saved?.longitude, closeTo(109.2396, 1e-9));

    await storage.saveOrigin(null);
    expect(await StorageService().savedOrigin(), isNull);
  });

  test('profil (nama & preferensi) tersimpan', () async {
    final StorageService storage = StorageService();
    await storage.saveUserName('Rina');
    await storage.setAutoLocation(false);
    await storage.setRestaurantReminder(true);

    final StorageService reloaded = StorageService();
    expect(await reloaded.userName(), 'Rina');
    expect(await reloaded.autoLocation(), isFalse);
    expect(await reloaded.restaurantReminder(), isTrue);
  });

  test('clearAll menghapus data dengan prefix mamyukk.', () async {
    final StorageService storage = StorageService();
    await storage.setOnboardingCompleted(true);
    await storage.saveFavoriteIds(<String>['w01']);
    await storage.saveUserName('Rina');

    await storage.clearAll();

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final Iterable<String> remaining = prefs.getKeys().where(
      (String key) => key.startsWith(StorageKeys.prefix),
    );
    expect(remaining, isEmpty);
  });
}
