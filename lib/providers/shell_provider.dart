import 'package:mamyukk/core/ui.dart';

/// State tab aktif pada bottom navigation.
///
/// Disimpan di provider (bukan hanya di `State` MainShell) supaya halaman
/// yang dibuka lewat route terpisah — misalnya detail warung — bisa
/// mengarahkan pengguna ke tab Peta/Favorit tanpa routing ganda.
class ShellProvider extends ChangeNotifier {
  ShellProvider({int initialTab = 0}) : _tab = initialTab;

  int _tab;

  int get tab => _tab;

  void selectTab(int index) {
    if (_tab == index) return;
    _tab = index;
    notifyListeners();
  }
}
