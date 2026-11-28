import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/app.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/home/home_screen.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// Memompa beberapa frame agar transisi & future (storage) ikut selesai.
Future<void> settleFlow(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Home menampilkan sapaan, lokasi, pencarian, dan section', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final WarungProvider warungProvider = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await warungProvider.load();
    final ProfileProvider profile = ProfileProvider(storage: StorageService());
    await profile.load();
    final LocationProvider location = LocationProvider(
      storage: StorageService(),
    )..useDemoLocation();

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: HomeScreen()),
        warungProvider: warungProvider,
        profileProvider: profile,
        locationProvider: location,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Mau makan apa hari ini?'), findsOneWidget);
    expect(find.textContaining('Foodies'), findsWidgets);
    expect(find.text('Di sekitarmu'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Bakso'), findsWidgets);
  });

  testWidgets('Home menyapa nama akun pengguna saat sudah login', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final WarungProvider warungProvider = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await warungProvider.load();
    final AuthProvider auth = AuthProvider();
    await auth.initialize();
    await auth.signUp(
      name: 'Rani',
      email: 'rani@mail.com',
      password: 'password123',
    );
    final ProfileProvider profile = ProfileProvider(storage: StorageService());
    await profile.load();

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: HomeScreen()),
        warungProvider: warungProvider,
        authProvider: auth,
        profileProvider: profile,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('Rani'), findsOneWidget);
    expect(find.textContaining('Foodies'), findsNothing);
  });

  testWidgets('Home menampilkan banner Mode Tanggal Tua', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final WarungProvider warungProvider = readyWarungProvider(
      origin: const Coordinate(latitude: -7.4249, longitude: 109.2396),
    );
    await warungProvider.load();

    await tester.pumpWidget(
      buildTestApp(
        home: const Scaffold(body: HomeScreen()),
        warungProvider: warungProvider,
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('MODE TANGGAL TUA'), findsOneWidget);
    expect(find.text('Cek sekarang'), findsOneWidget);
    expect(find.text('MODE BEGADANG · 21.00–04.00'), findsOneWidget);

    // Scroll ke bawah untuk memastikan rail rekomendasi ikut ter-render.
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Rekomendasi buat kamu'), findsOneWidget);
  });

  testWidgets('Alur splash → landing → tamu → onboarding → izin → home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MamyukkApp());
    await tester.pump(const Duration(milliseconds: 120));

    // Splash
    expect(find.text('Laper? Mamyukk aja!'), findsOneWidget);

    // Menunggu splash selesai (2,2s) + transisi halaman.
    await tester.pump(const Duration(milliseconds: 2300));
    await settleFlow(tester);

    // Belum punya sesi → landing page (Masuk / Buat akun / Tamu).
    expect(find.text('Buat akun baru'), findsOneWidget);
    expect(find.text('Lanjut sebagai tamu'), findsOneWidget);

    // Lanjut sebagai tamu → onboarding (karena onboarding belum selesai).
    await tester.tap(find.text('Lanjut sebagai tamu'));
    await settleFlow(tester);
    expect(find.text('Temukan warung terdekat'), findsOneWidget);

    // Onboarding: halaman 2 dan 3.
    await tester.tap(find.text('Lanjut'));
    await settleFlow(tester);
    expect(find.text('Cari sesuai budget'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await settleFlow(tester);
    expect(find.text('Jelajahi kuliner sekitar'), findsOneWidget);

    // Selesai onboarding → layar izin lokasi.
    await tester.tap(find.text('Mulai, Mamyukk!'));
    await settleFlow(tester);
    expect(find.text('Aktifkan lokasi'), findsOneWidget);

    // Lanjut dengan lokasi demo → shell (Home + bottom navigation).
    await tester.tap(find.text('Lanjut dengan lokasi demo'));
    await settleFlow(tester);
    expect(find.text('Jelajah'), findsWidgets);
    expect(find.text('Peta'), findsWidgets);
    expect(find.text('Favorit'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);
  });
}
