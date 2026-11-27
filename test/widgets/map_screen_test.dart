import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/main_shell.dart';
import 'package:mamyukk/screens/map/map_screen.dart';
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

  testWidgets('Tanpa API key: placeholder jujur, bukan peta tiruan', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: MapScreen()),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    expect(find.text('Peta warung'), findsOneWidget);
    expect(find.text('Google Maps belum aktif'), findsOneWidget);
    expect(find.textContaining('GOOGLE_MAPS_API_KEY'), findsOneWidget);
    // Tidak ada widget GoogleMap saat key belum diset.
    expect(find.textContaining('Daftar koordinat'), findsOneWidget);

    final WarungProvider provider = warungProvider;
    expect(
      find.text('Daftar koordinat (${provider.results.length} warung)'),
      findsOneWidget,
    );
  });

  testWidgets('Memilih titik menampilkan kartu info warung', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung first = warungProvider.results.first;

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: MapScreen()),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    // Daftar koordinat ada di bawah kartu konfigurasi → gulir dulu.
    await tester.scrollUntilVisible(
      find.text(first.name),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    await settleFlow(tester, frames: 3);
    await tester.tap(find.text(first.name).first, warnIfMissed: false);
    await settleFlow(tester);

    expect(warungProvider.mapFocusId, first.id);
    // Kartu info bawah: jarak + harga + tombol detail.
    expect(find.textContaining(first.distanceLabel), findsWidgets);
    expect(find.textContaining('Rp'), findsWidgets);
  });

  testWidgets('Fokus dari halaman lain langsung menampilkan kartu', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung target = warungProvider.byId('w06')!;
    warungProvider.focusOnMap(target.id);

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: MapScreen()),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    expect(warungProvider.mapFocusId, target.id);
    expect(find.text(target.name), findsWidgets);
  });

  testWidgets('Tab Peta bisa dibuka dari bottom navigation', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();

    await tester.pumpWidget(
      buildTestApp(
        home: const MainShell(initialIndex: 2),
        warungProvider: warungProvider,
      ),
    );
    await settleFlow(tester);

    expect(find.text('Peta'), findsWidgets);
    expect(find.text('Google Maps belum aktif'), findsOneWidget);
  });
}
