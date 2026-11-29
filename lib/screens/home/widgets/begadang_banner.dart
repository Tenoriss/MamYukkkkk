import 'package:mamyukk/core/constants/app_constants.dart';
import 'package:mamyukk/core/theme/app_colors.dart';
import 'package:mamyukk/core/theme/app_text_styles.dart';
import 'package:mamyukk/core/theme/clay.dart';
import 'package:mamyukk/core/ui.dart';
import 'package:mamyukk/providers/profile_provider.dart';
import 'package:mamyukk/providers/warung_provider.dart';
import 'package:mamyukk/widgets/clay_card.dart';
import 'package:mamyukk/widgets/illustration.dart';
import 'package:provider/provider.dart';

/// Banner informasi status Mode Begadang (21:00 – 04:00 pagi).
///
/// - Pada jam 21:00 – 04:00: seluruh tampilan & daftar warung sudah otomatis
///   menyesuaikan ke Mode Begadang (tidak perlu tombol "Masuk Mode Begadang" lagi).
/// - Di luar jam 21:00 – 04:00: tampil dalam status terkunci sampai pukul 21:00.
class BegadangBanner extends StatelessWidget {
  const BegadangBanner({this.onTap, super.key});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ProfileProvider profile = context.watch<ProfileProvider>();
    final int nightCount = context.watch<WarungProvider>().forBegadang().length;
    final bool isLocked = profile.isBegadangLocked;

    return ClayCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
      ),
      radius: AppRadius.lg,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isLocked
            ? const <Color>[Color(0xFFFFE5D4), Color(0xFFFAD3BC)]
            : AppColors.begadangBannerGradient,
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: Clay.decoration(
                    color: isLocked
                        ? AppColors.butterSoft
                        : AppColors.nightElevated,
                    radius: AppRadius.pill,
                    depth: ClayDepth.soft,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        isLocked
                            ? Icons.lock_clock_rounded
                            : Icons.nightlight_round,
                        size: 13,
                        color: isLocked
                            ? AppColors.primaryDark
                            : AppColors.butter,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isLocked
                            ? 'TERKUNCI · BUKA JAM 21.00'
                            : 'MODE BEGADANG AKTIF · 21.00–04.00',
                        style: AppTextStyles.micro.copyWith(
                          color: isLocked
                              ? AppColors.brown
                              : AppColors.butter,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Lapar waktu\nnugas malam?',
                  style: AppTextStyles.h2.copyWith(
                    color: isLocked ? AppColors.brown : AppColors.nightText,
                    fontSize: 19,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isLocked
                      ? 'Mode Begadang terkunci · aktif otomatis pukul 21.00–04.00'
                      : 'Tampilan & rekomendasi warung malam di bawah sudah aktif otomatis',
                  style: AppTextStyles.caption.copyWith(
                    color: isLocked
                        ? AppColors.brownSoft
                        : AppColors.nightSubtext,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: Clay.decoration(
                    color: isLocked
                        ? AppColors.white
                        : AppColors.nightElevated,
                    radius: AppRadius.pill,
                    depth: ClayDepth.soft,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        isLocked
                            ? Icons.lock_rounded
                            : Icons.check_circle_rounded,
                        size: 14,
                        color: isLocked
                            ? AppColors.brownSoft
                            : AppColors.mint,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isLocked
                            ? 'Terkunci · Buka Pukul 21.00'
                            : '$nightCount Warung Malam Buka Sekarang',
                        style: AppTextStyles.captionStrong.copyWith(
                          color: isLocked
                              ? AppColors.brown
                              : AppColors.nightText,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              width: 96,
              height: 96,
              child: FittedBox(
                fit: BoxFit.contain,
                child: ClayIllustration(
                  asset: AppAssets.mascot,
                  height: 96,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
