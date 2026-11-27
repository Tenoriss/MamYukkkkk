import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';

/// Jenis pesan singkat.
enum AppSnackType { info, success, warning, error }

/// Menampilkan snackbar bergaya clay.
void showAppSnackBar(
  BuildContext context,
  String message, {
  AppSnackType type = AppSnackType.info,
  SnackBarAction? action,
  Duration duration = const Duration(seconds: 3),
}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final (IconData, Color) visual = switch (type) {
    AppSnackType.info => (Icons.info_rounded, AppColors.butter),
    AppSnackType.success => (Icons.check_circle_rounded, AppColors.mint),
    AppSnackType.warning => (Icons.warning_amber_rounded, AppColors.butter),
    AppSnackType.error => (Icons.error_rounded, AppColors.danger),
  };
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration,
        backgroundColor: AppColors.brown,
        content: Row(
          children: <Widget>[
            Icon(visual.$1, color: visual.$2, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.background,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        action: action,
      ),
    );
}

/// Dialog konfirmasi bergaya clay. Mengembalikan `true` jika dikonfirmasi.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
  String cancelLabel = 'Batal',
  bool destructive = false,
}) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: Text(title, style: AppTextStyles.h3),
        content: Text(message, style: AppTextStyles.body),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              cancelLabel,
              style: AppTextStyles.label.copyWith(color: AppColors.muted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              confirmLabel,
              style: AppTextStyles.label.copyWith(
                color: destructive ? AppColors.danger : AppColors.primaryDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
