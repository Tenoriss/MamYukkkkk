import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/ui.dart';

/// Theme global Mamyukk.
///
/// Warna diambil dari [AppColors] dan font dari [AppTextStyles] sehingga
/// perubahan tema cukup dilakukan di satu tempat.
abstract final class AppTheme {
  static ThemeData get light {
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.white,
          primaryContainer: AppColors.peach,
          onPrimaryContainer: AppColors.brown,
          secondary: AppColors.mint,
          onSecondary: AppColors.brown,
          secondaryContainer: AppColors.mintSoft,
          onSecondaryContainer: AppColors.brown,
          tertiary: AppColors.butter,
          onTertiary: AppColors.brown,
          surface: AppColors.white,
          onSurface: AppColors.brown,
          surfaceContainerHighest: AppColors.peachSoft,
          error: AppColors.danger,
          onError: AppColors.white,
          outline: AppColors.hairline,
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      fontFamily: AppTextStyles.fontFamily,
      // Animasi ripple dimatikan karena setiap komponen clay punya animasi
      // tekan sendiri (lebih murah & konsisten).
      splashFactory: NoSplash.splashFactory,
      highlightColor: AppColors.transparent,
      hoverColor: AppColors.transparent,
      splashColor: AppColors.transparent,
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.display,
        headlineLarge: AppTextStyles.h1,
        headlineMedium: AppTextStyles.h2,
        titleMedium: AppTextStyles.h3,
        titleSmall: AppTextStyles.subtitle,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.bodyMedium,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
        labelMedium: AppTextStyles.captionStrong,
        labelSmall: AppTextStyles.micro,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.transparent,
        surfaceTintColor: AppColors.transparent,
        foregroundColor: AppColors.brown,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.h3,
        iconTheme: IconThemeData(color: AppColors.brown, size: 22),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.brown,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.background,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 1,
        space: 1,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.peach,
        selectionHandleColor: AppColors.primary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.peach,
        circularTrackColor: AppColors.creamDeep,
      ),
      iconTheme: const IconThemeData(color: AppColors.brown),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
