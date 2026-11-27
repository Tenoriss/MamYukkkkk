import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/utils/validators.dart';

void main() {
  test('warungName minimal 3 karakter', () {
    expect(Validators.warungName(''), contains('wajib diisi'));
    expect(Validators.warungName('ab'), contains('minimal 3'));
    expect(Validators.warungName('Bakso Pak Kumis'), isNull);
  });

  test('address minimal 8 karakter', () {
    expect(Validators.address('Jl. A'), contains('minimal 8'));
    expect(Validators.address('Jl. Overste Isdiman No. 12'), isNull);
  });

  test('description minimal 20 karakter', () {
    expect(Validators.description('Enak'), contains('minimal 20'));
    expect(
      Validators.description('Bakso urat dengan kuah kaldu sapi gurih.'),
      isNull,
    );
  });

  test('price harus angka positif', () {
    expect(Validators.price(''), contains('wajib diisi'));
    expect(Validators.price('abc'), contains('harus berupa angka'));
    expect(Validators.price('0'), contains('lebih dari 0'));
    expect(Validators.price('9000000'), contains('tidak masuk akal'));
    expect(Validators.price('15.000'), isNull);
  });

  test('latitude & longitude divalidasi rentangnya', () {
    expect(Validators.latitude('abc'), contains('harus berupa angka'));
    expect(Validators.latitude('-91'), contains('antara -90 dan 90'));
    expect(Validators.latitude('-7.4249'), isNull);
    expect(Validators.longitude('200'), contains('antara -180 dan 180'));
    expect(Validators.longitude('109,2396'), isNull);
  });

  test('coordinatePair menolak 0,0', () {
    expect(Validators.coordinatePair(0, 0), isNotNull);
    expect(Validators.coordinatePair(-7.4249, 109.2396), isNull);
    expect(Validators.coordinatePair(null, null), isNull);
  });

  test('parsing angka dengan format Indonesia', () {
    expect(Validators.toInt('15.000'), 15000);
    expect(Validators.toDouble('-7,4249'), -7.4249);
  });

  group('validator akun', () {
    test('accountName minimal 2 karakter & bukan angka saja', () {
      expect(Validators.accountName(''), 'Nama wajib diisi.');
      expect(Validators.accountName('A'), contains('minimal 2'));
      expect(Validators.accountName('  '), contains('wajib diisi'));
      expect(Validators.accountName('1234'), contains('hanya angka'));
      expect(Validators.accountName('Rani'), isNull);
      expect(
        Validators.accountName('a' * 41),
        contains('maksimal 40 karakter'),
      );
    });

    test('email menolak format salah', () {
      expect(Validators.email(null), 'Email wajib diisi.');
      expect(Validators.email('rani'), contains('Format email'));
      expect(Validators.email('rani@mail'), contains('Format email'));
      expect(Validators.email('rani@mail.com'), isNull);
      expect(Validators.email(' rani.w@mail.co.id '), isNull);
    });

    test('password minimal 8 karakter', () {
      expect(Validators.password(''), 'Password wajib diisi.');
      expect(Validators.password('pendek'), contains('minimal 8'));
      expect(Validators.password('password123'), isNull);
      expect(Validators.password('x' * 65), contains('maksimal 64 karakter'));
    });

    test('passwordConfirm harus sama', () {
      expect(
        Validators.passwordConfirm('', 'password123'),
        'Konfirmasi password wajib diisi.',
      );
      expect(
        Validators.passwordConfirm('password124', 'password123'),
        'Konfirmasi password belum sama.',
      );
      expect(Validators.passwordConfirm('password123', 'password123'), isNull);
    });
  });
}
