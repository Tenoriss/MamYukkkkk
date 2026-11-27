import 'package:mamyukk/core/ui.dart';

/// Akses ke bottom navigation dari screen mana pun di dalam shell.
class MainShellScope extends InheritedWidget {
  const MainShellScope({
    required this.selectTab,
    required this.currentIndex,
    required super.child,
    super.key,
  });

  final ValueChanged<int> selectTab;
  final int currentIndex;

  static MainShellScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MainShellScope>();

  static MainShellScope of(BuildContext context) {
    final MainShellScope? scope = maybeOf(context);
    assert(scope != null, 'MainShellScope tidak ditemukan di atas widget ini.');
    return scope!;
  }

  @override
  bool updateShouldNotify(MainShellScope oldWidget) =>
      oldWidget.currentIndex != currentIndex;
}

/// Indeks tab yang tersedia (biar tidak ada angka sihir di screen).
abstract final class MainTab {
  static const int home = 0;
  static const int explore = 1;
  static const int map = 2;
  static const int favorites = 3;
  static const int profile = 4;
}
