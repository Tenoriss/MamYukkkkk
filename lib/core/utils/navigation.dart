import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/models/warung.dart';

/// Helper navigasi agar screen tidak perlu tahu detail nama route.
abstract final class AppNavigation {
  static Future<dynamic> openWarungDetail(BuildContext context, Warung warung) {
    return Navigator.of(context).pushNamed(AppRoutes.detail, arguments: warung);
  }

  static Future<dynamic> openBudgetMode(BuildContext context) {
    return Navigator.of(context).pushNamed(AppRoutes.budget);
  }

  static Future<dynamic> openBegadangMode(BuildContext context) {
    return Navigator.of(context).pushNamed(AppRoutes.begadang);
  }

  static Future<dynamic> openAddWarung(BuildContext context) {
    return Navigator.of(context).pushNamed(AppRoutes.addWarung);
  }

  static Future<dynamic> openAbout(BuildContext context) {
    return Navigator.of(context).pushNamed(AppRoutes.about);
  }

  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.of(context).pop<T>(result);
  }
}
