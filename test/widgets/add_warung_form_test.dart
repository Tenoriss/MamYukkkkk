import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/add_warung/add_warung_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

Future<void> settleFlow(WidgetTester tester, {int frames = 8}) async {
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Isi satu field: gulir dulu (form panjang) lalu ketik.
Future<void> fillField(WidgetTester tester, String key, String value) async {
  final Finder field = find.byKey(Key(key));
  await tester.scrollUntilVisible(
    field,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await settleFlow(tester, frames: 2);
  await tester.enterText(field, value);
  await tester.pump();
}

/// Tombol "Simpan warung" ada di bawah form → gulir dulu baru ketuk.
Future<void> tapSave(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Simpan warung'),
    360,
    scrollable: find.byType(Scrollable).first,
  );
  await settleFlow(tester, frames: 3);
  await tester.tap(find.text('Simpan warung'), warnIfMissed: false);
  await settleFlow(tester);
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
    final WarungProvider provider = readyWarungProvider();
    await provider.load();
    return provider;
  }

  Future<WarungProvider> pumpForm(WidgetTester tester) async {
    final WarungProvider provider = await prepareProvider();
    await tester.pumpWidget(
      buildTestApp(home: const AddWarungScreen(), warungProvider: provider),
    );
    await settleFlow(tester);
    return provider;
  }

  testWidgets(
    'Form kosong menampilkan pesan validasi dan tidak menambah data',
    (WidgetTester tester) async {
      usePhoneViewport(tester);
      final WarungProvider warungProvider = await pumpForm(tester);
      final int before = warungProvider.all.length;

      await tapSave(tester);

      expect(find.textContaining('wajib diisi'), findsWidgets);
      expect(warungProvider.all.length, before);
    },
  );

  testWidgets('Alamat terlalu pendek ditolak', (WidgetTester tester) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await pumpForm(tester);
    final int before = warungProvider.all.length;

    await fillField(tester, 'add-name', 'Warung Bu Tini');
    await fillField(tester, 'add-address', 'Jl. A');
    await fillField(tester, 'add-description', 'Nasi rames murah buat kos.');
    await tapSave(tester);

    // Pesan error muncul di bawah field alamat → gulir kembali ke atas.
    await tester.scrollUntilVisible(
      find.byKey(const Key('add-address')),
      -240,
      scrollable: find.byType(Scrollable).first,
    );
    await settleFlow(tester, frames: 3);

    expect(find.textContaining('minimal 8 karakter'), findsOneWidget);
    expect(warungProvider.all.length, before);
  });

  testWidgets('Harga maks < harga min memunculkan error kisaran', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await pumpForm(tester);
    final int before = warungProvider.all.length;

    await fillField(tester, 'add-name', 'Warung Bu Tini');
    await fillField(tester, 'add-address', 'Jl. Kauman No. 3, Purwokerto');
    await fillField(tester, 'add-description', 'Nasi rames murah buat kos.');
    await fillField(tester, 'add-price-min', '15000');
    await fillField(tester, 'add-price-max', '9000');
    await tapSave(tester);

    expect(find.textContaining('tidak boleh lebih kecil'), findsOneWidget);
    expect(warungProvider.all.length, before);
  });

  testWidgets('Data valid menambahkan warung ke state lokal', (
    WidgetTester tester,
  ) async {
    usePhoneViewport(tester);
    final WarungProvider warungProvider = await pumpForm(tester);
    final int before = warungProvider.all.length;

    await fillField(tester, 'add-name', 'Warung Bu Tini');
    await fillField(tester, 'add-address', 'Jl. Kauman No. 3, Purwokerto');
    await fillField(tester, 'add-description', 'Nasi rames murah buat kos.');
    await fillField(tester, 'add-price-min', '8000');
    await fillField(tester, 'add-price-max', '12000');
    await fillField(tester, 'add-latitude', '-7.4251');
    await fillField(tester, 'add-longitude', '109.2412');
    await tapSave(tester);

    expect(warungProvider.all.length, before + 1);
    final Warung? created = warungProvider.all
        .where((Warung w) => w.name == 'Warung Bu Tini')
        .firstOrNull;
    expect(created, isNotNull);
    expect(created!.priceMin, 8000);
    expect(created.priceMax, 12000);
    expect(created.latitude, closeTo(-7.4251, 1e-9));
    expect(created.isLocalDraft, isTrue);
  });
}
