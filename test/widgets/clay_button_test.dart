import 'package:flutter_test/flutter_test.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/widgets/clay_button.dart';

void main() {
  testWidgets('menampilkan label dan bisa ditekan', (
    WidgetTester tester,
  ) async {
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ClayButton(
              label: 'Aktifkan lokasi',
              icon: Icons.my_location_rounded,
              onPressed: () => taps++,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Aktifkan lokasi'), findsOneWidget);
    expect(find.byIcon(Icons.my_location_rounded), findsOneWidget);

    await tester.tap(find.text('Aktifkan lokasi'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 1);
  });

  testWidgets('tombol disabled tidak memicu aksi', (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ClayButton(label: 'Nonaktif', onPressed: null)),
      ),
    );

    await tester.tap(find.text('Nonaktif'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 0);
  });

  testWidgets('state loading menampilkan progress indicator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ClayButton(
            label: 'Menyimpan',
            isLoading: true,
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
