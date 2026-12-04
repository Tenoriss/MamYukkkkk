import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/utils/formatters.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/food_category.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/begadang/begadang_screen.dart';
import 'package:mamyukk/screens/budget/budget_screen.dart';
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

  testWidgets('Mode Tanggal Tua menampilkan rekomendasi hemat', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();

    await tester.pumpWidget(
      buildTestApp(home: const BudgetScreen(), warungProvider: warungProvider),
    );
    await settleFlow(tester);

    expect(find.text('Mode Tanggal Tua'), findsOneWidget);
    expect(find.text('Paling worth it'), findsOneWidget);
    expect(find.text('Budget sekali makan'), findsOneWidget);
    expect(find.text('Kategori makanan'), findsOneWidget);
    // Info jumlah warung hemat + harga termurah.
    expect(find.textContaining('warung di bawah'), findsOneWidget);

    // Semua item yang tampil memang di bawah budget default (Rp 10.000).
    final List<Warung> cheap = warungProvider.forBudget(10000);
    expect(cheap, isNotEmpty);
    expect(cheap.every((Warung w) => w.priceMin <= 10000), isTrue);
    expect(
      find.textContaining(Formatters.rupiah(cheap.first.priceMin)),
      findsWidgets,
    );
  });

  testWidgets('Filter kategori menyaring daftar hemat', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();

    await tester.pumpWidget(
      buildTestApp(home: const BudgetScreen(), warungProvider: warungProvider),
    );
    await settleFlow(tester);

    // Chip "Bakso" ada di posisi awal rail kategori (selalu terlihat).
    const FoodCategory target = FoodCategory.bakso;
    final List<Warung> bakso = warungProvider.forBudget(
      10000,
      category: target,
    );
    expect(bakso, isNotEmpty);

    await tester.tap(find.text(target.label).first);
    await settleFlow(tester);

    expect(find.textContaining(bakso.first.name), findsWidgets);
    expect(
      find.textContaining('${bakso.length} warung di bawah'),
      findsOneWidget,
    );
    // Semua hasil benar-benar kategori bakso.
    expect(bakso.every((Warung w) => w.category == target), isTrue);
  });

  testWidgets('Memilih budget lebih besar menambah pilihan', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final int defaultCount = warungProvider.forBudget(10000, limit: 20).length;
    final int cheapCount = warungProvider.forBudget(8000, limit: 20).length;
    final int generousCount = warungProvider.forBudget(20000, limit: 20).length;

    await tester.pumpWidget(
      buildTestApp(home: const BudgetScreen(), warungProvider: warungProvider),
    );
    await settleFlow(tester);

    expect(
      find.textContaining('$defaultCount warung di bawah'),
      findsOneWidget,
    );

    await tester.tap(find.text('≤ Rp 8rb'));
    await settleFlow(tester);
    expect(find.textContaining('$cheapCount warung di bawah'), findsOneWidget);

    await tester.tap(find.text('≤ Rp 10rb'));
    await settleFlow(tester);
    expect(
      find.textContaining('$defaultCount warung di bawah'),
      findsOneWidget,
    );
    expect(cheapCount, lessThanOrEqualTo(defaultCount));
    expect(generousCount, greaterThanOrEqualTo(defaultCount));
  });

  testWidgets('Mode Begadang menampilkan warung malam & mengaktifkan mode gelap', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final ProfileProvider profileProvider = ProfileProvider(
      storage: StorageService(),
    );
    await profileProvider.load();

    await tester.pumpWidget(
      buildTestApp(
        home: const BegadangScreen(),
        warungProvider: warungProvider,
        profileProvider: profileProvider,
      ),
    );
    await settleFlow(tester);

    expect(find.text('Mode Begadang'), findsOneWidget);
    expect(find.text('Paling pas buat begadang'), findsOneWidget);
    expect(
      find.textContaining('warung buka di jam begadang (21.00 – 04.00 pagi)'),
      findsOneWidget,
    );
    expect(profileProvider.begadangMode, isTrue);
  });
}
