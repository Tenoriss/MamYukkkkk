import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/models/warung_order.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/order_provider.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final Warung w01 = MockWarungs.all.firstWhere((Warung w) => w.id == 'w01');
  final Warung w06 = MockWarungs.all.firstWhere((Warung w) => w.id == 'w06');

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AuthProvider', () {
    test('status awal unknown lalu signedOut setelah initialize', () async {
      final AuthProvider auth = AuthProvider();
      expect(auth.status, AuthStatus.unknown);
      expect(auth.canBrowse, isFalse);

      await auth.initialize();
      expect(auth.status, AuthStatus.signedOut);
      expect(auth.isSignedIn, isFalse);
      expect(auth.displayName, 'Tamu');
    });

    test('signUp mengubah status jadi signedIn', () async {
      final AuthProvider auth = AuthProvider();
      await auth.initialize();

      final bool ok = await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      expect(ok, isTrue);
      expect(auth.status, AuthStatus.signedIn);
      expect(auth.isSignedIn, isTrue);
      expect(auth.canBrowse, isTrue);
      expect(auth.displayName, 'Rani');
      expect(auth.errorMessage, isNull);
    });

    test('signIn salah mengisi errorMessage & errorField', () async {
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      await auth.signOut();

      final bool ok = await auth.signIn(
        email: 'rani@mail.com',
        password: 'salahsekali',
      );
      expect(ok, isFalse);
      expect(auth.isSignedIn, isFalse);
      expect(auth.errorMessage, 'Password salah. Periksa lagi ya.');
      expect(auth.errorField, 'password');

      auth.clearError();
      expect(auth.errorMessage, isNull);
      expect(auth.errorField, isNull);
    });

    test('continueAsGuest: tamu bisa menjelajah, tidak bisa memesan', () async {
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.continueAsGuest();

      expect(auth.isGuest, isTrue);
      expect(auth.isSignedIn, isFalse);
      expect(auth.canBrowse, isTrue);
      expect(auth.displayName, 'Tamu');
    });

    test('signOut kembali ke signedOut', () async {
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      await auth.signOut();

      expect(auth.status, AuthStatus.signedOut);
      expect(auth.account, isNull);
      expect(auth.isSignedIn, isFalse);
    });

    test('sesi dipulihkan oleh instance baru (app dibuka ulang)', () async {
      final AuthProvider first = AuthProvider();
      await first.initialize();
      await first.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );

      final AuthProvider second = AuthProvider();
      await second.initialize();
      expect(second.isSignedIn, isTrue);
      expect(second.displayName, 'Rani');
    });

    test('initialize idempoten (tidak menimpa status)', () async {
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      expect(auth.status, AuthStatus.signedOut);
      await auth.initialize();
      expect(auth.status, AuthStatus.signedOut);
    });

    test('updateName memperbarui displayName akun yang sedang login', () async {
      final AuthProvider auth = AuthProvider();
      await auth.initialize();
      await auth.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );

      await auth.updateName('Rani Putri');
      expect(auth.displayName, 'Rani Putri');
      expect(auth.account?.name, 'Rani Putri');
    });
  });

  group('OrderProvider', () {
    test('create menambah pesanan terbaru di atas & total dihitung', () async {
      final OrderProvider orders = OrderProvider();
      await orders.load();
      expect(orders.isEmpty, isTrue);

      await orders.create(warung: w01, quantity: 2, note: ' tanpa sambal ');
      await orders.create(warung: w06, quantity: 1);

      expect(orders.count, 2);
      expect(orders.orders.first.warungId, 'w06');
      expect(orders.orders.last.note, 'tanpa sambal');
      expect(orders.orders.last.quantityLabel, '2 porsi');
      expect(orders.totalMin, w06.priceMin + w01.priceMin * 2);
    });

    test('pesanan bertahan setelah provider dibuat ulang', () async {
      final OrderProvider orders = OrderProvider();
      await orders.load();
      await orders.create(warung: w01, quantity: 3);

      final OrderProvider reopened = OrderProvider();
      await reopened.load();
      expect(reopened.count, 1);
      expect(reopened.orders.single.quantity, 3);
      expect(reopened.orders.single.status, OrderStatus.draftLocal);
    });

    test('remove & clear mengosongkan riwayat', () async {
      final OrderProvider orders = OrderProvider();
      await orders.load();
      final WarungOrder a = await orders.create(warung: w01, quantity: 1);
      await orders.create(warung: w06, quantity: 1);

      await orders.remove(a.id);
      expect(orders.count, 1);
      expect(await StorageService().orders(), hasLength(1));

      await orders.clear();
      expect(orders.isEmpty, isTrue);
      expect(await StorageService().orders(), isEmpty);
    });

    test('data rusak di storage tidak membuat crash', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'mamyukk.orders': <String>['bukan json'],
      });
      final OrderProvider orders = OrderProvider();
      await orders.load();
      expect(orders.isEmpty, isTrue);
    });
  });
}
