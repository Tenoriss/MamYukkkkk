import 'package:flutter/services.dart';

import 'package:mamyukk/app.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/ui.dart';

/// Entry point Mamyukk — Fase 1 (frontend).
void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Ikon status bar gelap di atas latar cream.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Aplikasi dirancang untuk portrait; layout tetap adaptif terhadap lebar.
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MamyukkApp());
}
