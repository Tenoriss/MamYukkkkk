import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/utils/navigation.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/shell_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/detail/restaurant_detail_screen.dart';
import 'package:mamyukk/screens/main_shell.dart';
import 'package:mamyukk/screens/main_shell_scope.dart';
import 'package:mamyukk/widgets/food_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

Future<void> settleFlow(WidgetTester tester, {int frames = 10}) async {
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

  int indexedStackIndex(WidgetTester tester) {
    final IndexedStack stack = tester.widget<IndexedStack>(
      find.byType(IndexedStack),
    );
    return stack.index ?? 0;
  }

  testWidgets('Bottom navigation menampilkan 5 tab & berpindah halaman', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final ShellProvider shell = ShellProvider();

    await tester.pumpWidget(
      buildTestApp(
        home: const MainShell(),
        warungProvider: warungProvider,
        shellProvider: shell,
      ),
    );
    await settleFlow(tester);

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Jelajah'), findsWidgets);
    expect(find.text('Peta'), findsWidgets);
    expect(find.text('Favorit'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);

    for (final (String label, int index) in <(String, int)>[
      ('Jelajah', MainTab.explore),
      ('Favorit', MainTab.favorites),
      ('Profil', MainTab.profile),
      ('Home', MainTab.home),
    ]) {
      await tester.tap(find.text(label).last);
      await settleFlow(tester);
      expect(shell.tab, index, reason: 'tab $label harus aktif');
      expect(indexedStackIndex(tester), index);
    }
  });

  testWidgets('Detail dibuka dari kartu Home lalu kembali dengan benar', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();

    await tester.pumpWidget(
      buildTestApp(home: const MainShell(), warungProvider: warungProvider),
    );
    await settleFlow(tester);

    // Kartu "Di sekitarmu" pada Home.
    final Finder card = find.byType(FoodCard).first;
    await tester.ensureVisible(card);
    await settleFlow(tester, frames: 3);
    await tester.tap(card, warnIfMissed: false);
    await settleFlow(tester);

    expect(find.byType(RestaurantDetailScreen), findsOneWidget);
    expect(find.text('Petunjuk arah'), findsOneWidget);

    // Tombol kembali pada detail.
    await tester.tap(find.byTooltip('Kembali').first);
    await settleFlow(tester);

    expect(find.byType(RestaurantDetailScreen), findsNothing);
    // Kembali ke shell (Home masih dalam posisi scroll sebelumnya).
    expect(find.byType(MainShell), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
  });

  testWidgets('Helper AppNavigation membuka detail lewat named route', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final Warung warung = warungProvider.byId('w06')!;
    late BuildContext ctx;

    await tester.pumpWidget(
      buildTestApp(
        home: Builder(
          builder: (BuildContext context) {
            ctx = context;
            return const Scaffold(body: SizedBox.shrink());
          },
        ),
        warungProvider: warungProvider,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
    await settleFlow(tester);

    AppNavigation.openWarungDetail(ctx, warung);
    await settleFlow(tester);

    expect(find.byType(RestaurantDetailScreen), findsOneWidget);
    expect(find.text(warung.name), findsWidgets);

    // Pop lewat helper.
    AppNavigation.pop(ctx);
    await settleFlow(tester);
    expect(find.byType(RestaurantDetailScreen), findsNothing);
  });

  testWidgets('ShellProvider bisa dipakai lintas halaman (lihat di peta)', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await prepareProvider();
    final ShellProvider shell = ShellProvider();

    await tester.pumpWidget(
      buildTestApp(
        home: const MainShell(),
        warungProvider: warungProvider,
        shellProvider: shell,
      ),
    );
    await settleFlow(tester);

    expect(shell.tab, MainTab.home);
    shell.selectTab(MainTab.map);
    await settleFlow(tester);

    expect(indexedStackIndex(tester), MainTab.map);
    expect(find.text('Google Maps belum aktif'), findsOneWidget);
  });
}
