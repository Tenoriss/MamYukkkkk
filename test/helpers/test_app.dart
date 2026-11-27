import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/theme/app_theme.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/data/mock_data/mock_warungs.dart';
import 'package:mamyukk/data/repositories/warung_repository.dart';
import 'package:mamyukk/models/coordinate.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/providers/auth_provider.dart';
import 'package:mamyukk/providers/favorites_provider.dart';
import 'package:mamyukk/providers/location_provider.dart';
import 'package:mamyukk/providers/order_provider.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/shell_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/services/storage_service.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Membungkus widget dengan provider yang dipakai aplikasi.
Widget buildTestApp({
  required Widget home,
  WarungProvider? warungProvider,
  FavoritesProvider? favoritesProvider,
  LocationProvider? locationProvider,
  ProfileProvider? profileProvider,
  ShellProvider? shellProvider,
  AuthProvider? authProvider,
  OrderProvider? orderProvider,
  StorageService? storageService,
  RouteFactory? onGenerateRoute,
}) {
  final StorageService storage = storageService ?? StorageService();
  return MultiProvider(
    providers: <SingleChildWidget>[
      ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider ?? AuthProvider(),
      ),
      ChangeNotifierProvider<OrderProvider>.value(
        value: orderProvider ?? OrderProvider(storage: storage),
      ),
      ChangeNotifierProvider<LocationProvider>.value(
        value: locationProvider ?? LocationProvider(storage: storage),
      ),
      ChangeNotifierProvider<WarungProvider>.value(
        value:
            warungProvider ??
            (WarungProvider(
              repository: MockWarungRepository(latency: Duration.zero),
            )..load()),
      ),
      ChangeNotifierProvider<FavoritesProvider>.value(
        value: favoritesProvider ?? FavoritesProvider(storage: storage),
      ),
      ChangeNotifierProvider<ProfileProvider>.value(
        value: profileProvider ?? ProfileProvider(storage: storage),
      ),
      ChangeNotifierProvider<ShellProvider>.value(
        value: shellProvider ?? ShellProvider(),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: home,
      onGenerateRoute: onGenerateRoute ?? AppRoutes.onGenerateRoute,
    ),
  );
}

/// Provider warung siap pakai (data mock, tanpa latensi).
WarungProvider readyWarungProvider({Coordinate? origin}) {
  final WarungProvider provider = WarungProvider(
    repository: MockWarungRepository(
      latency: Duration.zero,
      seed: List<Warung>.of(MockWarungs.all),
    ),
  );
  if (origin != null) provider.setOrigin(origin);
  return provider;
}
