// Entry point KHUSUS screenshot dokumentasi (bukan bagian aplikasi).
//
// Dipakai untuk mengambil gambar layar yang butuh state tertentu (mis. sudah
// login sebagai Rani) tanpa mengubah kode aplikasi. Jalankan:
//   flutter build web -t tool/screenshot_app.dart -o build/shot
// lalu buka `index.html?screen=order` atau `index.html?screen=profile`.
import 'package:mamyukk/core/theme/app_theme.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:provider/single_child_widget.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/models/user_account.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/order_provider.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/shell_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/screens/main_shell.dart';
import 'package:mamyukk/screens/order/order_screen.dart';
import 'package:mamyukk/services/auth_repository.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:provider/provider.dart';

/// Repository palsu: selalu menganggap pengguna sudah login sebagai "Rani".
class _DemoAuthRepository implements AuthRepository {
  static final UserAccount _account = UserAccount(
    id: 'usr-demo',
    name: 'Rani',
    email: 'rani@mamyukk.app',
    createdAt: DateTime(2026, 11, 20),
  );

  @override
  Future<UserAccount?> restoreSession() async => _account;

  @override
  Future<UserAccount> signUp({
    required String name,
    required String email,
    required String password,
  }) async => _account;

  @override
  Future<UserAccount> signIn({
    required String email,
    required String password,
  }) async => _account;

  @override
  Future<UserAccount> updateName(String name) async =>
      _account.copyWith(name: name);

  @override
  Future<void> continueAsGuest() async {}

  @override
  Future<bool> isGuest() async => false;

  @override
  Future<void> signOut() async {}
}

void main() {
  final StorageService storage = StorageService();
  final Warung warung = MockWarungs.all.firstWhere((Warung w) => w.id == 'w06');
  final String screen = Uri.base.queryParameters['screen'] ?? 'order';

  runApp(
    MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<AuthProvider>(
          create: (_) =>
              AuthProvider(repository: _DemoAuthRepository())..initialize(),
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => OrderProvider(storage: storage)..load(),
        ),
        ChangeNotifierProvider<LocationProvider>(
          create: (_) => LocationProvider(storage: storage)..initialize(),
        ),
        ChangeNotifierProvider<WarungProvider>(
          create: (_) => WarungProvider()..load(),
        ),
        ChangeNotifierProvider<FavoritesProvider>(
          create: (_) => FavoritesProvider(storage: storage)..load(),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(storage: storage)..load(),
        ),
        ChangeNotifierProvider<ShellProvider>(create: (_) => ShellProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: screen == 'profile'
            ? const MainShell(initialIndex: 4)
            : OrderScreen(warung: warung),
      ),
    ),
  );
}
