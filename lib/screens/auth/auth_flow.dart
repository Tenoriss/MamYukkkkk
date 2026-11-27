import 'package:mamyukk/core/config/app_routes.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/services/storage_service.dart';

/// Tujuan halaman setelah login/daftar berhasil.
///
/// Bila onboarding belum pernah diselesaikan, pengguna baru diarahkan ke
/// onboarding dulu; selebihnya langsung ke Home.
/// Helper bersama: tuju halaman setelah login/daftar berhasil.
Future<void> goAfterAuth(BuildContext context) async {
  final bool onboardingDone = await StorageService().isOnboardingCompleted();
  if (!context.mounted) return;
  await Navigator.of(context).pushNamedAndRemoveUntil(
    onboardingDone ? AppRoutes.shell : AppRoutes.onboarding,
    (Route<dynamic> route) => false,
  );
}
