import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/shell_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/explore/explore_screen.dart';
import 'package:mamyukk/screens/favorites/favorites_screen.dart';
import 'package:mamyukk/screens/home/home_screen.dart';
import 'package:mamyukk/screens/main_shell_scope.dart';
import 'package:mamyukk/screens/map/map_screen.dart';
import 'package:mamyukk/screens/profile/profile_screen.dart';
import 'package:mamyukk/widgets/bottom_navigation.dart';
import 'package:provider/provider.dart';

/// Kerangka utama: 5 tab + bottom navigation clay.
class MainShell extends StatefulWidget {
  const MainShell({this.initialIndex = MainTab.home, super.key});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  LocationProvider? _location;

  /// Tab aktif dibaca dari [ShellProvider] agar halaman lain (detail warung)
  /// bisa memindahkan tab tanpa membuat route duplikat.
  int get _index =>
      context.select<ShellProvider, int>((ShellProvider shell) => shell.tab);

  @override
  void initState() {
    super.initState();
    if (widget.initialIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ShellProvider>().selectTab(widget.initialIndex);
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _location = context.read<LocationProvider>();
      _location!.addListener(_syncOrigin);
      _syncOrigin();
    });
  }

  @override
  void dispose() {
    _location?.removeListener(_syncOrigin);
    super.dispose();
  }

  /// Meneruskan koordinat terbaru ke [WarungProvider] (hitung ulang jarak).
  void _syncOrigin() {
    final LocationProvider? location = _location;
    if (location == null || !mounted) return;
    context.read<WarungProvider>().setOrigin(location.coordinate);
  }

  void _select(int index) {
    context.read<ShellProvider>().selectTab(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: MainShellScope(
        selectTab: _select,
        currentIndex: _index,
        child: IndexedStack(
          index: _index,
          children: const <Widget>[
            HomeScreen(),
            ExploreScreen(),
            MapScreen(),
            FavoritesScreen(),
            ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: MamyukkBottomNav(
        currentIndex: _index,
        onSelect: _select,
      ),
    );
  }
}
