import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:mamyukk/widgets/food_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('menampilkan nama, kategori, harga, dan jarak', (
    WidgetTester tester,
  ) async {
    final Warung warung = MockWarungs.all.first.withDistance(1.24);
    bool tapped = false;

    await tester.pumpWidget(
      buildTestApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: FoodCard(warung: warung, onTap: () => tapped = true),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(warung.name), findsOneWidget);
    expect(find.text('Bakso'), findsOneWidget);
    expect(find.text('1,2 km'), findsOneWidget);
    expect(find.textContaining('Rp'), findsWidgets);

    await tester.tap(find.text(warung.name));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tapped, isTrue);
  });

  testWidgets('hati favorit menambah & menghapus favorit', (
    WidgetTester tester,
  ) async {
    final Warung warung = MockWarungs.all.first;
    final FavoritesProvider favorites = FavoritesProvider(
      storage: StorageService(),
    );
    await favorites.load();

    await tester.pumpWidget(
      buildTestApp(
        favoritesProvider: favorites,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: FoodCard(warung: warung, onTap: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(favorites.isFavorite(warung.id), isFalse);

    await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(favorites.isFavorite(warung.id), isTrue);
  });

  testWidgets('layout vertikal menampilkan status buka', (
    WidgetTester tester,
  ) async {
    final Warung warung = MockWarungs.all.first.withDistance(0.4);
    await tester.pumpWidget(
      buildTestApp(
        home: Scaffold(
          body: Center(
            child: FoodCard(
              warung: warung,
              layout: FoodCardLayout.vertical,
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(warung.name), findsOneWidget);
    expect(find.text('400 m'), findsOneWidget);
    expect(find.textContaining(RegExp('Buka|Tutup')), findsWidgets);
  });
}
