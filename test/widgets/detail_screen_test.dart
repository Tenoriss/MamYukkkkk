import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/detail/restaurant_detail_screen.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

Future<void> settleFlow(WidgetTester tester, {int frames = 8}) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<WarungProvider> prepareProvider() async {
    final WarungProvider provider = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await provider.load();
    return provider;
  }

  testWidgets('Detail menampilkan info lengkap warung', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung warung = warungProvider.byId('w06')!; // Soto Ayam Bu Yem

    await tester.pumpWidget(
      buildTestApp(
        home: RestaurantDetailScreen(warung: warung),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    expect(find.text(warung.name), findsWidgets);
    expect(find.text(warung.categoryLabel), findsOneWidget);
    expect(find.text(warung.address), findsOneWidget);
    expect(find.text('Jam buka'), findsOneWidget);
    expect(find.textContaining('Rp'), findsWidgets);
    expect(
      find.textContaining(Formatters.decimal(warung.rating, digits: 1)),
      findsWidgets,
    );
    // Jarak (Haversine) ikut tampil di halaman detail.
    expect(find.text(warung.distanceLabel), findsWidgets);
    expect(find.text('Tentang warung'), findsOneWidget);
    expect(find.textContaining('data contoh'), findsOneWidget);
  });

  testWidgets('Detail: tombol petunjuk arah & favorit tersedia', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung warung = warungProvider.byId('w06')!;

    await tester.pumpWidget(
      buildTestApp(
        home: RestaurantDetailScreen(warung: warung),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    expect(find.text('Petunjuk arah'), findsOneWidget);
    expect(find.text('Simpan ke favorit'), findsOneWidget);
  });

  testWidgets('Detail: toggle favorit mengubah state & tersimpan', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung warung = warungProvider.byId('w06')!;
    final FavoritesProvider favorites = FavoritesProvider(
      storage: StorageService(),
    );
    await favorites.load();

    await tester.pumpWidget(
      buildTestApp(
        home: RestaurantDetailScreen(warung: warung),
        warungProvider: warungProvider,
        favoritesProvider: favorites,
      ),
    );
    await settleFlow(tester);

    await tester.ensureVisible(find.text('Simpan ke favorit'));
    await settleFlow(tester, frames: 3);
    await tester.tap(find.text('Simpan ke favorit'), warnIfMissed: false);
    await settleFlow(tester);

    expect(favorites.isFavorite(warung.id), isTrue);
    expect(find.text('Tersimpan di favorit'), findsOneWidget);

    // Tersimpan di SharedPreferences → tetap ada setelah "buka ulang".
    final FavoritesProvider reloaded = FavoritesProvider(
      storage: StorageService(),
    );
    await reloaded.load();
    expect(reloaded.isFavorite(warung.id), isTrue);
  });

  testWidgets('Detail: blok lokasi menampilkan koordinat saat tanpa API key', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung warung = warungProvider.byId('w06')!;

    await tester.pumpWidget(
      buildTestApp(
        home: RestaurantDetailScreen(warung: warung),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    expect(find.text('Lokasi pada peta'), findsOneWidget);
    expect(find.text('Koordinat warung'), findsOneWidget);
    expect(
      find.textContaining(warung.latitude.toStringAsFixed(5)),
      findsOneWidget,
    );
    // Jujur: menyebut butuh API key, bukan menampilkan peta tiruan.
    expect(find.textContaining('GOOGLE_MAPS_API_KEY'), findsOneWidget);
    expect(find.text('Lihat di peta'), findsOneWidget);
    expect(find.text('Google Maps'), findsOneWidget);
  });

  testWidgets('Detail: "Lihat di peta" memilih warung untuk tab Peta', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung warung = warungProvider.byId('w06')!;

    await tester.pumpWidget(
      buildTestApp(
        home: RestaurantDetailScreen(warung: warung),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    await tester.ensureVisible(find.text('Lihat di peta'));
    await settleFlow(tester, frames: 3);
    await tester.tap(find.text('Lihat di peta'), warnIfMissed: false);
    await settleFlow(tester);

    expect(warungProvider.mapFocusId, warung.id);
    expect(MockWarungs.all.length, 12);
  });
}
