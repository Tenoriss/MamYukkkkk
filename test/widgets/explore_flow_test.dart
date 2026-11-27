import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/explore/explore_screen.dart';
import 'package:mamyukk/screens/favorites/favorites_screen.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// Memompa beberapa frame agar debounce pencarian & future storage selesai.
Future<void> settleFlow(WidgetTester tester, {int frames = 10}) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Widget screen(Widget child) => Scaffold(body: child);

  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('Explore menyaring daftar saat pengguna mengetik', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warung = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await warung.load();

    await tester.pumpWidget(
      buildTestApp(home: screen(const ExploreScreen()), warungProvider: warung),
    );
    await settleFlow(tester);

    expect(find.text('Soto Ayam Bu Yem'), findsOneWidget);
    expect(find.text('12 warung ditemukan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bakso');
    await tester.pump(const Duration(milliseconds: 400));
    await settleFlow(tester);

    expect(warung.query, 'bakso');
    expect(find.text('Bakso Pak Kumis'), findsOneWidget);
    expect(find.text('Soto Ayam Bu Yem'), findsNothing);
  });

  testWidgets('Pencarian tanpa hasil menampilkan empty state', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warung = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await warung.load();

    await tester.pumpWidget(
      buildTestApp(home: screen(const ExploreScreen()), warungProvider: warung),
    );
    await settleFlow(tester);

    await tester.enterText(find.byType(TextField), 'sushi mahal');
    await tester.pump(const Duration(milliseconds: 400));
    await settleFlow(tester);

    expect(find.text('Belum ada yang cocok'), findsOneWidget);
  });

  testWidgets('Chip kategori & sorting mengubah hasil', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warung = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await warung.load();

    await tester.pumpWidget(
      buildTestApp(home: screen(const ExploreScreen()), warungProvider: warung),
    );
    await settleFlow(tester);

    // Sorting "Termurah" mengaktifkan urutan harga.
    // Rail sorting bisa lebih lebar dari viewport di layar sempit.
    await tester.ensureVisible(find.text('Termurah'));
    await settleFlow(tester, frames: 3);
    await tester.tap(find.text('Termurah'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 200));
    await settleFlow(tester);
    expect(warung.sort.label, 'Termurah');

    // Tap chip kategori "Bakso" pada rail kategori.
    await tester.tap(find.text('Bakso').first);
    await tester.pump(const Duration(milliseconds: 200));
    await settleFlow(tester);

    expect(warung.category.label, 'Bakso');
    expect(find.text('Soto Ayam Bu Yem'), findsNothing);
    expect(find.text('Bakso Pak Kumis'), findsOneWidget);
  });

  testWidgets('Favorit: toggle dari Explore lalu tampil di halaman favorit', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warung = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await warung.load();
    final FavoritesProvider favorites = FavoritesProvider(
      storage: StorageService(),
    );
    await favorites.load();

    await tester.pumpWidget(
      buildTestApp(
        home: screen(const FavoritesScreen()),
        warungProvider: warung,
        favoritesProvider: favorites,
      ),
    );
    await settleFlow(tester);

    // Empty state tampil lebih dulu.
    expect(find.text('Belum ada favorit'), findsOneWidget);

    await favorites.toggle('w01');
    await settleFlow(tester);

    expect(favorites.count, 1);
    expect(find.text('Bakso Pak Kumis'), findsOneWidget);
    expect(find.text('Belum ada favorit'), findsNothing);

    await favorites.toggle('w01');
    await settleFlow(tester);
    expect(find.text('Belum ada favorit'), findsOneWidget);
  });
}
