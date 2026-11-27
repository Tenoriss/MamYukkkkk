import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_theme.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/order_provider.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/shell_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:provider/provider.dart';

/// Root aplikasi: menyediakan seluruh provider + tema + routing.
class MamyukkApp extends StatefulWidget {
  const MamyukkApp({super.key});

  @override
  State<MamyukkApp> createState() => _MamyukkAppState();
}

class _MamyukkAppState extends State<MamyukkApp> {
  /// Satu instance storage dipakai bersama semua provider.
  final StorageService _storage = StorageService();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..initialize(),
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (_) => OrderProvider(storage: _storage)..load(),
        ),
        ChangeNotifierProvider<LocationProvider>(
          create: (_) => LocationProvider(storage: _storage)..initialize(),
        ),
        ChangeNotifierProvider<WarungProvider>(
          create: (_) => WarungProvider()..load(),
        ),
        ChangeNotifierProvider<FavoritesProvider>(
          create: (_) => FavoritesProvider(storage: _storage)..load(),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(storage: _storage)..load(),
        ),
        ChangeNotifierProvider<ShellProvider>(create: (_) => ShellProvider()),
      ],
      child: Consumer<ProfileProvider>(
        builder: (BuildContext context, ProfileProvider profile, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: profile.begadangMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            builder: (BuildContext context, Widget? child) {
              // Batasi skala teks agar layout clay tetap rapi di semua perangkat.
              final MediaQueryData media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: media.textScaler.clamp(
                    minScaleFactor: 0.9,
                    maxScaleFactor: 1.25,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
