import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/order_provider.dart';
import 'package:mamyukk/screens/auth/login_screen.dart';
import 'package:mamyukk/screens/auth/signup_screen.dart';
import 'package:mamyukk/screens/detail/restaurant_detail_screen.dart';
import 'package:mamyukk/screens/landing/landing_screen.dart';
import 'package:mamyukk/screens/order/order_screen.dart';
import 'package:mamyukk/screens/profile/profile_screen.dart';
import 'package:mamyukk/widgets/clay_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

/// Viewport tinggi supaya semua field form terlihat tanpa scroll.
void useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1440, 3600);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

Warung warungById(String id) =>
    MockWarungs.all.firstWhere((Warung w) => w.id == id);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('LandingScreen', () {
    testWidgets('menampilkan tiga pilihan: masuk, daftar, tamu', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      await tester.pumpWidget(buildTestApp(home: const LandingScreen()));
      await settle(tester);

      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Buat akun baru'), findsOneWidget);
      expect(find.text('Lanjut sebagai tamu'), findsOneWidget);
      expect(find.textContaining('Untuk memesan'), findsOneWidget);
    });

    testWidgets('tombol Masuk membuka halaman login', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      await tester.pumpWidget(buildTestApp(home: const LandingScreen()));
      await settle(tester);

      await tester.tap(find.text('Masuk'));
      await settle(tester);

      expect(find.text('Selamat datang kembali'), findsOneWidget);
    });

    testWidgets('tombol Buat akun membuka halaman daftar', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      await tester.pumpWidget(buildTestApp(home: const LandingScreen()));
      await settle(tester);

      await tester.tap(find.text('Buat akun baru'));
      await settle(tester);

      expect(find.text('Daftar dulu, yuk'), findsOneWidget);
    });

    testWidgets('Lanjut sebagai tamu menyimpan status tamu & lanjut app', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await tester.pumpWidget(
        buildTestApp(home: const LandingScreen(), authProvider: auth),
      );
      await settle(tester);

      await tester.tap(find.text('Lanjut sebagai tamu'));
      await settle(tester);

      expect(auth.isGuest, isTrue);
      // Onboarding belum selesai → halaman perkenalan tampil.
      expect(find.text('Temukan warung terdekat'), findsOneWidget);
    });
  });

  group('LoginScreen', () {
    testWidgets('validasi form: email & password wajib diisi', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      await tester.pumpWidget(buildTestApp(home: const LoginScreen()));
      await settle(tester);

      await tester.tap(find.widgetWithText(ClayButton, 'Masuk'));
      await settle(tester);

      expect(find.text('Email wajib diisi.'), findsOneWidget);
      expect(find.text('Password wajib diisi.'), findsOneWidget);
    });

    testWidgets('email belum terdaftar menampilkan pesan ramah', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      await tester.pumpWidget(buildTestApp(home: const LoginScreen()));
      await settle(tester);

      await tester.enterText(
        find.byType(TextFormField).first,
        'tidakada@mail.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.widgetWithText(ClayButton, 'Masuk'));
      await settle(tester);

      expect(
        find.text('Email belum terdaftar. Daftar dulu, yuk.'),
        findsOneWidget,
      );
    });

    testWidgets('login berhasil menutup halaman dengan hasil true', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      // Siapkan akun dulu lewat provider.
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      await auth.signOut();

      bool? result;
      await tester.pumpWidget(
        buildTestApp(
          authProvider: auth,
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: ClayButtonProbe(
                  onPressed: () async {
                    result = await Navigator.of(
                      context,
                    ).pushNamed<bool>('/login');
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await settle(tester);

      await tester.tap(find.text('Buka'));
      await settle(tester);
      expect(find.text('Selamat datang kembali'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'rani@mail.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.widgetWithText(ClayButton, 'Masuk'));
      await settle(tester);

      expect(result, isTrue);
      expect(auth.isSignedIn, isTrue);
      expect(find.text('Selamat datang kembali'), findsNothing);
    });
  });

  group('SignUpScreen', () {
    testWidgets('validasi: konfirmasi password harus sama', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      await tester.pumpWidget(buildTestApp(home: const SignUpScreen()));
      await settle(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'Rani');
      await tester.enterText(find.byType(TextFormField).at(1), 'rani@mail.com');
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'password124');
      await tester.tap(find.text('Buat akun & masuk'));
      await settle(tester);

      expect(find.text('Konfirmasi password belum sama.'), findsOneWidget);
    });

    testWidgets('daftar berhasil → akun aktif dan halaman ditutup', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();

      await tester.pumpWidget(
        buildTestApp(authProvider: auth, home: const SignUpScreen()),
      );
      await settle(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'Rani');
      await tester.enterText(find.byType(TextFormField).at(1), 'rani@mail.com');
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'password123');
      await tester.tap(find.text('Buat akun & masuk'));
      await settle(tester);

      expect(auth.isSignedIn, isTrue);
      expect(auth.displayName, 'Rani');
    });
  });

  group('OrderScreen', () {
    testWidgets('menambah porsi mengubah estimasi total', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );

      final Warung warung = warungById('w01');
      await tester.pumpWidget(
        buildTestApp(
          home: OrderScreen(warung: warung),
          authProvider: auth,
        ),
      );
      await settle(tester);

      expect(find.text('1'), findsOneWidget);
      await tester.tap(find.byTooltip('Tambah porsi'));
      await settle(tester);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('pengguna yang sudah masuk bisa menyimpan pesanan', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      final OrderProvider orders = OrderProvider();
      await orders.load();

      await tester.pumpWidget(
        buildTestApp(
          home: OrderScreen(warung: warungById('w06')),
          authProvider: auth,
          orderProvider: orders,
        ),
      );
      await settle(tester);

      await tester.tap(find.text('Simpan pesanan'));
      await settle(tester);

      expect(find.text('Pesanan tercatat'), findsOneWidget);
      expect(orders.count, 1);
      expect(orders.orders.single.warungId, 'w06');
      expect(orders.orders.single.quantity, 1);
    });

    testWidgets('pengguna yang belum masuk tidak bisa menyimpan pesanan', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      final OrderProvider orders = OrderProvider();
      await orders.load();

      await tester.pumpWidget(
        buildTestApp(
          home: OrderScreen(warung: warungById('w01')),
          authProvider: auth,
          orderProvider: orders,
        ),
      );
      await settle(tester);

      expect(
        find.textContaining('Fitur pesan khusus pengguna'),
        findsOneWidget,
      );
      expect(find.text('Simpan pesanan'), findsNothing);
      expect(orders.isEmpty, isTrue);
    });
  });

  group('Profil & mode tamu', () {
    testWidgets('tamu bisa keluar dari mode tamu dan kembali ke landing', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.continueAsGuest();

      await tester.pumpWidget(
        buildTestApp(home: const ProfileScreen(), authProvider: auth),
      );
      await settle(tester);

      expect(find.text('Kamu sedang bertamu'), findsOneWidget);
      expect(find.text('Keluar dari mode tamu'), findsOneWidget);

      await tester.ensureVisible(find.text('Keluar dari mode tamu'));
      await settle(tester);
      await tester.tap(find.text('Keluar dari mode tamu'));
      await settle(tester);
      expect(find.text('Keluar dari mode tamu?'), findsOneWidget);

      await tester.tap(find.text('Keluar').last);
      await settle(tester);

      expect(auth.isGuest, isFalse);
      expect(auth.status, AuthStatus.signedOut);
      // Kembali ke landing page.
      expect(find.text('Buat akun baru'), findsOneWidget);
    });

    testWidgets(
      'pengguna yang masuk hanya melihat profil akunnya (tanpa akun demo Foodies)',
      (WidgetTester tester) async {
        useTallViewport(tester);
        final AuthProvider auth = AuthProvider();
        await auth.initialize();
        await auth.signUp(
          name: 'Rani',
          email: 'rani@mail.com',
          password: 'password123',
        );

        await tester.pumpWidget(
          buildTestApp(home: const ProfileScreen(), authProvider: auth),
        );
        await settle(tester);

        expect(find.text('Rani'), findsOneWidget);
        expect(find.text('rani@mail.com'), findsOneWidget);
        expect(find.text('Foodies'), findsNothing);
        expect(find.text('Kamu sedang bertamu'), findsNothing);
        expect(find.text('Keluar'), findsOneWidget);
        expect(find.text('Keluar dari mode tamu'), findsNothing);
      },
    );

    testWidgets('pengguna yang masuk bisa mengubah nama profilnya', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );

      await tester.pumpWidget(
        buildTestApp(home: const ProfileScreen(), authProvider: auth),
      );
      await settle(tester);

      await tester.tap(find.text('Ubah'));
      await settle(tester);
      expect(find.text('Ubah nama'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Rani Putri');
      await tester.tap(find.text('Simpan'));
      await settle(tester);

      expect(auth.displayName, 'Rani Putri');
      expect(find.text('Rani Putri'), findsOneWidget);
      expect(find.text('Foodies'), findsNothing);
    });
  });

  group('Detail warung & fitur pesan', () {
    testWidgets('belum masuk → tombol "Masuk untuk pesan"', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await tester.pumpWidget(
        buildTestApp(
          home: RestaurantDetailScreen(warung: warungById('w01')),
          authProvider: auth,
        ),
      );
      await settle(tester);

      expect(find.text('Masuk untuk pesan'), findsOneWidget);
      expect(find.text('Pesan makanan'), findsNothing);
    });

    testWidgets('sudah masuk → tombol "Pesan makanan" membuka form pesan', (
      WidgetTester tester,
    ) async {
      useTallViewport(tester);
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      await tester.pumpWidget(
        buildTestApp(
          home: RestaurantDetailScreen(warung: warungById('w01')),
          authProvider: auth,
        ),
      );
      await settle(tester);

      expect(find.text('Pesan makanan'), findsOneWidget);
      await tester.ensureVisible(find.text('Pesan makanan'));
      await settle(tester);
      await tester.tap(find.text('Pesan makanan'));
      await settle(tester);

      expect(find.widgetWithText(OrderScreen, 'Jumlah porsi'), findsOneWidget);
    });
  });
}

/// Tombol uji ringan dengan teks tetap (menghindari duplikat label "Masuk").
class ClayButtonProbe extends StatelessWidget {
  const ClayButtonProbe({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(onPressed: onPressed, child: const Text('Buka'));
  }
}
