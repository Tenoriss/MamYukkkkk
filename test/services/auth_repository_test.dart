import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/models/user_account.dart';
import 'package:mamyukk/services/auth_repository.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('LocalAuthRepository.signUp', () {
    test('membuat akun, menyimpan sesi, dan mengembalikan akun', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      final UserAccount account = await repo.signUp(
        name: '  Rani  ',
        email: '  Rani@Mail.com ',
        password: 'password123',
      );

      expect(account.name, 'Rani');
      expect(account.email, 'rani@mail.com');
      expect(account.id, startsWith('usr-'));

      // Sesi langsung aktif.
      expect(await repo.restoreSession(), isNotNull);
      expect((await repo.restoreSession())!.email, 'rani@mail.com');
    });

    test('password tidak disimpan sebagai plaintext', () async {
      await LocalAuthRepository().signUp(
        name: 'Budi',
        email: 'budi@mail.com',
        password: 'rahasia123',
      );

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String raw =
          prefs.getString(StorageKeys.accounts) ?? <String>[].toString();
      expect(raw.contains('rahasia123'), isFalse);
      expect(raw.contains('passwordHash'), isTrue);
      expect(raw.contains('salt'), isTrue);
    });

    test('email dobel (beda huruf besar/kecil) ditolak', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      await repo.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );

      expect(
        () => repo.signUp(
          name: 'Rani Lain',
          email: 'RANI@mail.com',
          password: 'password456',
        ),
        throwsA(
          isA<AuthException>()
              .having((AuthException e) => e.field, 'field', 'email')
              .having(
                (AuthException e) => e.message,
                'message',
                contains('sudah terdaftar'),
              ),
        ),
      );
    });

    test('salt berbeda untuk dua akun dengan password sama', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      await repo.signUp(
        name: 'Satu',
        email: 'satu@mail.com',
        password: 'password123',
      );
      await repo.signUp(
        name: 'Dua',
        email: 'dua@mail.com',
        password: 'password123',
      );

      final List<Map<String, Object?>> accounts = await StorageService()
          .accounts();
      expect(accounts.length, 2);
      expect(accounts[0]['salt'], isNot(accounts[1]['salt']));
      expect(accounts[0]['passwordHash'], isNot(accounts[1]['passwordHash']));
    });
  });

  group('LocalAuthRepository.signIn', () {
    test('berhasil dengan email & password benar', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      await repo.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      await repo.signOut();

      final UserAccount account = await repo.signIn(
        email: '  RANI@mail.com ',
        password: 'password123',
      );
      expect(account.name, 'Rani');
      expect(await repo.restoreSession(), isNotNull);
    });

    test('password salah memberi pesan jelas', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      await repo.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );

      expect(
        () => repo.signIn(email: 'rani@mail.com', password: 'salahbanget'),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.message,
            'message',
            'Password salah. Periksa lagi ya.',
          ),
        ),
      );
    });

    test('email belum terdaftar memberi pesan jelas', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      expect(
        () => repo.signIn(email: 'tidakada@mail.com', password: 'password123'),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.message,
            'message',
            'Email belum terdaftar. Daftar dulu, yuk.',
          ),
        ),
      );
    });
  });

  group('sesi & tamu', () {
    test(
      'sesi bertahan di instance baru (simulasi app dibuka ulang)',
      () async {
        await LocalAuthRepository().signUp(
          name: 'Rani',
          email: 'rani@mail.com',
          password: 'password123',
        );

        final UserAccount? restored = await LocalAuthRepository()
            .restoreSession();
        expect(restored?.email, 'rani@mail.com');
      },
    );

    test('mode tamu tersimpan, lalu hilang setelah signOut', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      await repo.continueAsGuest();
      expect(await repo.isGuest(), isTrue);
      expect(await repo.restoreSession(), isNull);

      await repo.signOut();
      expect(await repo.isGuest(), isFalse);
    });

    test('signOut menghapus sesi tapi akun tetap tersimpan', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      await repo.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );
      await repo.signOut();

      expect(await repo.restoreSession(), isNull);
      // Masih bisa login lagi dengan akun yang sama.
      expect(
        await repo.signIn(email: 'rani@mail.com', password: 'password123'),
        isA<UserAccount>(),
      );
    });

    test('updateName memperbarui nama akun yang sedang aktif', () async {
      final LocalAuthRepository repo = LocalAuthRepository();
      await repo.signUp(
        name: 'Rani',
        email: 'rani@mail.com',
        password: 'password123',
      );

      final UserAccount updated = await repo.updateName('  Rani Putri  ');
      expect(updated.name, 'Rani Putri');
      expect(updated.email, 'rani@mail.com');

      final UserAccount? restored = await LocalAuthRepository()
          .restoreSession();
      expect(restored?.name, 'Rani Putri');
    });
  });

  group('helper', () {
    test('normalizeEmail merapikan spasi & huruf besar', () {
      expect(LocalAuthRepository.normalizeEmail(' A@B.CoM '), 'a@b.com');
    });

    test('hashPassword deterministik untuk salt sama', () {
      final String a = LocalAuthRepository.hashPassword('abc', 'salt');
      final String b = LocalAuthRepository.hashPassword('abc', 'salt');
      final String c = LocalAuthRepository.hashPassword('abc', 'salt2');
      expect(a, b);
      expect(a, isNot(c));
      expect(a.length, 64);
    });
  });
}
