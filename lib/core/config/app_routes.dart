import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';
import 'package:mamyukk/screens/add_warung/add_warung_screen.dart';
import 'package:mamyukk/screens/auth/login_screen.dart';
import 'package:mamyukk/screens/auth/signup_screen.dart';
import 'package:mamyukk/screens/begadang/begadang_screen.dart';
import 'package:mamyukk/screens/budget/budget_screen.dart';
import 'package:mamyukk/screens/detail/restaurant_detail_screen.dart';
import 'package:mamyukk/screens/landing/landing_screen.dart';
import 'package:mamyukk/screens/location/location_permission_screen.dart';
import 'package:mamyukk/screens/main_shell.dart';
import 'package:mamyukk/screens/onboarding/onboarding_screen.dart';
import 'package:mamyukk/screens/order/order_screen.dart';
import 'package:mamyukk/screens/profile/about_screen.dart';
import 'package:mamyukk/screens/splash/splash_screen.dart';

/// Nama route aplikasi (navigation 2.0 sederhana dengan `Navigator`).
abstract final class AppRoutes {
  static const String splash = '/';
  static const String landing = '/landing';
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String order = '/order';
  static const String onboarding = '/onboarding';
  static const String location = '/location';
  static const String shell = '/home';
  static const String detail = '/detail';
  static const String budget = '/budget';
  static const String begadang = '/begadang';
  static const String addWarung = '/add-warung';
  static const String about = '/about';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.landing:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const LandingScreen(),
        );
      case AppRoutes.login:
        return ClayPageRoute<bool>(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case AppRoutes.signUp:
        return ClayPageRoute<bool>(
          settings: settings,
          builder: (_) => const SignUpScreen(),
        );
      case AppRoutes.order:
        final Object? orderArgs = settings.arguments;
        if (orderArgs is Warung) {
          return ClayPageRoute<void>(
            settings: settings,
            builder: (_) => OrderScreen(warung: orderArgs),
          );
        }
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case AppRoutes.onboarding:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      case AppRoutes.location:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const LocationPermissionScreen(),
        );
      case AppRoutes.shell:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case AppRoutes.budget:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const BudgetScreen(),
        );
      case AppRoutes.begadang:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const BegadangScreen(),
        );
      case AppRoutes.addWarung:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const AddWarungScreen(),
        );
      case AppRoutes.about:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        );
      case AppRoutes.detail:
        final Object? args = settings.arguments;
        if (args is Warung) {
          return ClayPageRoute<void>(
            settings: settings,
            builder: (_) => RestaurantDetailScreen(warung: args),
          );
        }
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case AppRoutes.splash:
      default:
        return ClayPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
    }
  }
}

/// Transisi halaman: fade + geser halus (ringan, tanpa paket tambahan).
class ClayPageRoute<T> extends PageRouteBuilder<T> {
  ClayPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: AppDurations.pageTransition,
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
            ) => builder(context),
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondaryAnimation,
              Widget child,
            ) {
              final CurvedAnimation curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
                reverseCurve: Curves.easeInCubic,
              );
              return FadeTransition(
                opacity: curved,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(curved),
                  child: child,
                ),
              );
            },
      );
}
